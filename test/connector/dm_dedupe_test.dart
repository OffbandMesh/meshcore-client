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

/// The same inbound DM arriving more than once (#1465).
///
/// A sender whose ACKs never make it back retries, and the protocol keeps the
/// original timestamp across attempts (the ACK hash is computed over it), so
/// the retries reach us as copies of one message. Dropping them was already
/// the intent; what this covers is the cases the old check could not see:
/// a thread that is not in memory, a timestamp that moved, and a copy that
/// arrives behind a burst of other traffic.
///
/// Plain tests, not widget tests: the conversation read is a real store read,
/// and a fake clock never lets it finish.
void main() {
  late OffbandDatabase db;

  final selfKey = Uint8List.fromList(List<int>.filled(32, 0xAA));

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

  /// Sender timestamps are seconds, and a retry carries the original.
  const baseSeconds = 1790000000;

  Uint8List inboundDm(int keyByte, String text, {int atSecond = baseSeconds}) {
    final b = BytesBuilder()
      ..addByte(respCodeContactMsgRecv)
      ..add(List<int>.filled(6, keyByte))
      ..addByte(0)
      ..addByte(txtTypePlain)
      ..add(u32(atSecond))
      ..add(ascii.encode(text))
      ..addByte(0);
    return b.toBytes();
  }

  Future<MeshCoreConnector> connect() async {
    final c = MeshCoreConnector();
    addTearDown(c.dispose);
    c.sendFrameOverrideForTest = (_) {};
    c.setSelfPublicKeyForTest(selfKey);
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

  /// The inbound path reads the conversation before deciding, so a single
  /// microtask is not enough to see the result.
  Future<void> settle() async {
    for (var i = 0; i < 8; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  /// Puts the contact in this radio's cache, and optionally some history on
  /// disk, the way an earlier session would have left them.
  Future<void> seedContact(
    int keyByte,
    String name, {
    List<String> history = const [],
  }) async {
    final first = await connect();
    syncContact(first, keyByte, name);
    await settle();
    for (final text in history) {
      first.handleFrameForTest(inboundDm(keyByte, text));
      await settle();
    }
  }

  test('a copy of a message from an earlier session is dropped', () async {
    // A guard, and it passes on base: the duplicate check never sees this
    // one, because the conversation is not in memory when the copy arrives.
    // What collapses the pair is the count-matching merge in
    // _readConversation, when the history is later read off disk. Here to
    // keep that path honest, not to prove the check works.
    await seedContact(0x41, 'Soren', history: ['I have a T-Deck']);
    final c = await connect();
    final soren = c.contacts.firstWhere((x) => x.name == 'Soren');
    expect(c.getMessages(soren), isEmpty, reason: 'precondition: not loaded');

    c.handleFrameForTest(inboundDm(0x41, 'I have a T-Deck'));
    await settle();

    await c.ensureConversationLoaded(soren.publicKeyHex);
    expect(c.getMessages(soren), hasLength(1));
  });

  test('a copy whose timestamp moved on is dropped', () async {
    await seedContact(0x42, 'Pell');
    final c = await connect();
    final pell = c.contacts.firstWhere((x) => x.name == 'Pell');
    syncContact(c, 0x42, 'Pell');
    await settle();

    c.handleFrameForTest(inboundDm(0x42, 'on my way', atSecond: baseSeconds));
    await settle();
    c.handleFrameForTest(
      inboundDm(0x42, 'on my way', atSecond: baseSeconds + 1),
    );
    await settle();

    expect(c.getMessages(pell), hasLength(1));
  });

  test('a copy arriving behind a burst is dropped', () async {
    // The old check looked at the last ten messages only.
    await seedContact(0x43, 'Rune');
    final c = await connect();
    final rune = c.contacts.firstWhere((x) => x.name == 'Rune');
    syncContact(c, 0x43, 'Rune');
    await settle();

    c.handleFrameForTest(inboundDm(0x43, 'the repeater is down'));
    await settle();
    for (var i = 0; i < 11; i++) {
      c.handleFrameForTest(
        inboundDm(0x43, 'filler $i', atSecond: baseSeconds + 1 + i),
      );
      await settle();
    }
    c.handleFrameForTest(inboundDm(0x43, 'the repeater is down'));
    await settle();

    expect(c.getMessages(rune), hasLength(12));
  });

  test('a late older arrival at the tail does not hide a copy', () async {
    // A queued sync hands over messages the radio held, so the newest entry
    // in the conversation is not always the newest message. Stopping the
    // search at the first entry outside the window would have given up on
    // that entry and missed the copy sitting behind it.
    await seedContact(0x46, 'Tove');
    final c = await connect();
    final tove = c.contacts.firstWhere((x) => x.name == 'Tove');
    syncContact(c, 0x46, 'Tove');
    await settle();

    c.handleFrameForTest(inboundDm(0x46, 'the gate is open'));
    await settle();
    c.handleFrameForTest(
      inboundDm(0x46, 'held since this morning', atSecond: baseSeconds - 3600),
    );
    await settle();
    c.handleFrameForTest(
      inboundDm(0x46, 'the gate is open', atSecond: baseSeconds + 5),
    );
    await settle();

    expect(c.getMessages(tove), hasLength(2));
  });

  test('the same word answered again after we spoke is kept', () async {
    // "Are you at the car?" "no" "Did you find the keys?" "no". The second
    // "no" is inside the window and identical, and it is not a copy: our own
    // message sits between them, which no retry train ever does.
    await seedContact(0x47, 'Juno');
    final c = await connect();
    final juno = c.contacts.firstWhere((x) => x.name == 'Juno');
    syncContact(c, 0x47, 'Juno');
    await settle();

    c.handleFrameForTest(inboundDm(0x47, 'no'));
    await settle();
    await c.sendMessage(juno, 'did you find the keys?');
    await settle();
    c.handleFrameForTest(inboundDm(0x47, 'no', atSecond: baseSeconds + 45));
    await settle();

    expect(
      c.getMessages(juno).where((m) => !m.isOutgoing),
      hasLength(2),
      reason: 'a word used twice, not a retry',
    );
  });

  test('the same words sent again later are kept', () async {
    // Someone who answers "ok" twice in a conversation means it twice.
    await seedContact(0x44, 'Marn');
    final c = await connect();
    final marn = c.contacts.firstWhere((x) => x.name == 'Marn');
    syncContact(c, 0x44, 'Marn');
    await settle();

    c.handleFrameForTest(inboundDm(0x44, 'ok'));
    await settle();
    c.handleFrameForTest(inboundDm(0x44, 'ok', atSecond: baseSeconds + 3600));
    await settle();

    expect(c.getMessages(marn), hasLength(2));
  });

  test('a dropped copy does not bump the thread', () async {
    // A duplicate that still moved the contact's last-message time pushed the
    // thread back to the top of the DMs list, which is half the annoyance.
    await seedContact(0x45, 'Isla');
    final c = await connect();
    final isla = c.contacts.firstWhere((x) => x.name == 'Isla');
    syncContact(c, 0x45, 'Isla');
    await settle();

    DateTime lastMessageAt() => c.contacts
        .firstWhere((x) => x.publicKeyHex == isla.publicKeyHex)
        .lastMessageAt;

    c.handleFrameForTest(inboundDm(0x45, 'heading home'));
    await settle();
    final afterFirst = lastMessageAt();

    c.handleFrameForTest(
      inboundDm(0x45, 'heading home', atSecond: baseSeconds + 2),
    );
    await settle();

    expect(lastMessageAt(), afterFirst);
  });
}
