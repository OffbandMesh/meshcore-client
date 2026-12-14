import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The contract of `ensureConversationLoaded` (#1431).
///
/// The chat screen awaits it and then reads the conversation straight away, to
/// place the unread divider and the jump-to-oldest-unread target. So the
/// future has to mean "the history is in memory", including when the
/// open-time read and the sync-time read race for the same contact, which is
/// exactly what happens in the window the bug lives in.
///
/// These are plain tests on purpose: a widget test runs on a fake clock, where
/// awaiting a store read without pumping never returns.
void main() {
  late OffbandDatabase db;

  final selfKey = Uint8List.fromList(List<int>.filled(32, 0xAA));
  final otherRadioKey = Uint8List.fromList(List<int>.filled(32, 0xBB));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    db = OffbandDatabase(NativeDatabase.memory());
    BlobStore.overrideForTest(BlobStore(db));
  });

  tearDown(() async {
    BlobStore.clearTestOverride();
    await db.close();
  });

  Uint8List u32(int v) =>
      Uint8List(4)..buffer.asByteData().setUint32(0, v, Endian.little);

  Uint8List contactFrame(int keyByte, String name) {
    final b = BytesBuilder()
      ..addByte(respCodeContact)
      ..add(List<int>.filled(32, keyByte))
      ..addByte(advTypeChat)
      ..addByte(0)
      ..addByte(0xFF)
      ..add(List<int>.filled(64, 0))
      ..add(Uint8List(32)..setRange(0, name.length, name.codeUnits))
      ..add(u32(1790000000))
      ..add(u32(0))
      ..add(u32(0))
      ..add(u32(1790000000));
    return b.toBytes();
  }

  Uint8List inboundDm(int keyByte, String text) {
    final b = BytesBuilder()
      ..addByte(respCodeContactMsgRecv)
      ..add(List<int>.filled(6, keyByte))
      ..addByte(0)
      ..addByte(txtTypePlain)
      ..add([0, 0, 0, 0])
      ..add(ascii.encode(text))
      ..addByte(0);
    return b.toBytes();
  }

  Future<MeshCoreConnector> connect([Uint8List? radioKey]) async {
    final c = MeshCoreConnector();
    addTearDown(c.dispose);
    c.sendFrameOverrideForTest = (_) {};
    c.setSelfPublicKeyForTest(radioKey ?? selfKey);
    c.wireMessageStoreForTest();
    c.setConnectedForTest();
    await c.loadContactCacheForTest(c.selfPublicKeyHex);
    return c;
  }

  void syncContact(MeshCoreConnector c, int keyByte, String name) {
    c.handleFrameForTest(
      Uint8List.fromList([respCodeContactsStart, ...u32(1)]),
    );
    c.handleFrameForTest(contactFrame(keyByte, name));
    c.handleFrameForTest(Uint8List.fromList([respCodeEndOfContacts]));
  }

  /// History on disk for [radioKey], written by an earlier session.
  Future<void> seedHistory(
    int keyByte,
    String name,
    List<String> texts, {
    Uint8List? radioKey,
  }) async {
    final first = await connect(radioKey);
    syncContact(first, keyByte, name);
    await Future<void>.delayed(Duration.zero);
    for (final text in texts) {
      first.handleFrameForTest(inboundDm(keyByte, text));
      await Future<void>.delayed(Duration.zero);
    }
  }

  test('awaiting the load means the history is in memory', () async {
    await seedHistory(0x41, 'Soren', ['at the gate']);
    final c = await connect();
    final soren = c.contacts.firstWhere((x) => x.name == 'Soren');
    expect(c.getMessages(soren), isEmpty, reason: 'precondition');

    await c.ensureConversationLoaded(soren.publicKeyHex);

    expect(c.getMessages(soren), hasLength(1));
  });

  test('a second caller waits for the read already in flight', () async {
    // Without the in-flight map the second caller got a future that was
    // already complete, so awaiting it meant nothing and the caller carried
    // on with an empty conversation.
    await seedHistory(0x42, 'Pell', ['one', 'two', 'three']);
    final c = await connect();
    final pell = c.contacts.firstWhere((x) => x.name == 'Pell');

    final first = c.ensureConversationLoaded(pell.publicKeyHex);
    final second = c.ensureConversationLoaded(pell.publicKeyHex);
    await second;

    expect(
      c.getMessages(pell),
      hasLength(3),
      reason: 'the second future resolved before the first read finished',
    );
    await first;
  });

  test('the load settles once, however many callers ask', () async {
    await seedHistory(0x43, 'Rune', ['only one']);
    final c = await connect();
    final rune = c.contacts.firstWhere((x) => x.name == 'Rune');

    await Future.wait([
      c.ensureConversationLoaded(rune.publicKeyHex),
      c.ensureConversationLoaded(rune.publicKeyHex),
      c.ensureConversationLoaded(rune.publicKeyHex),
    ]);

    expect(c.getMessages(rune), hasLength(1));
  });

  test('a load asked for after the history is in memory is free', () async {
    await seedHistory(0x44, 'Tam', ['hello']);
    final c = await connect();
    final tam = c.contacts.firstWhere((x) => x.name == 'Tam');
    await c.ensureConversationLoaded(tam.publicKeyHex);

    await c.ensureConversationLoaded(tam.publicKeyHex);

    expect(c.getMessages(tam), hasLength(1));
  });

  test('one radio\'s history does not load into another radio', () async {
    // A chat outlives a disconnect: this read can land after a different
    // radio has connected (#853).
    await seedHistory(0x45, 'Vess', ['on the far radio']);
    final c = await connect();
    final vess = c.contacts.firstWhere((x) => x.name == 'Vess');

    final load = c.ensureConversationLoaded(vess.publicKeyHex);
    c.setSelfPublicKeyForTest(otherRadioKey);
    await load;

    expect(
      c.getMessages(vess),
      isEmpty,
      reason: "the first radio's messages were written under the second",
    );
  });
}
