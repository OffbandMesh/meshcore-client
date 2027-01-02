// #1480: saving radio settings (Tx power and the rest) calls
// refreshDeviceInfo, and the SELF_INFO that answers it re-ran the connect-time
// history load. Channel history came back out of order until a reconnect.

import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/models/channel_message.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

const int _slot = 0;
final Uint8List _psk = Uint8List.fromList(List<int>.generate(16, (i) => i + 1));

Uint8List _u32(int v) =>
    Uint8List(4)..buffer.asByteData().setUint32(0, v, Endian.little);

Uint8List _selfInfo() =>
    (BytesBuilder()
          ..addByte(respCodeSelfInfo)
          ..addByte(advTypeChat)
          ..addByte(20)
          ..addByte(22)
          ..add(List<int>.filled(pubKeySize, 0x5A))
          ..add(_u32(0))
          ..add(_u32(0))
          ..addByte(0)
          ..addByte(0)
          ..addByte(0)
          ..addByte(0)
          ..add(_u32(910525000))
          ..add(_u32(62500))
          ..addByte(7)
          ..addByte(5)
          ..add(utf8.encode('Base'))
          ..addByte(0))
        .toBytes();

List<int> _channelInfo() => [
  respCodeChannelInfo,
  _slot,
  ...'Public'.codeUnits,
  ...List<int>.filled(32 - 'Public'.length, 0),
  ..._psk,
];

Uint8List _queueFrame(int ts, String text) =>
    (BytesBuilder()
          ..addByte(respCodeChannelMsgRecvV3)
          ..addByte(0)
          ..addByte(0)
          ..addByte(0)
          ..addByte(_slot)
          ..addByte(1)
          ..addByte(txtTypePlain)
          ..add(_u32(ts))
          ..add(utf8.encode('Alice: $text'))
          ..addByte(0))
        .toBytes();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late OffbandDatabase db;
  late MeshCoreConnector connector;

  List<ChannelMessage> messages() =>
      connector.channelMessagesForTest[_slot] ?? const [];

  Future<void> settle() async {
    for (var i = 0; i < 20; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    db = OffbandDatabase(NativeDatabase.memory());
    BlobStore.overrideForTest(BlobStore(db));
    connector = MeshCoreConnector();
    connector.setConnectedForTest();
    connector.sendFrameOverrideForTest = (_) {};
    // The connect handshake: SELF_INFO answers a device query.
    await connector.refreshDeviceInfo();
    connector.handleFrameForTest(_selfInfo());
    await settle();
    await connector.getChannels(maxChannels: 1, force: true);
    connector.handleFrameForTest(_channelInfo());
    await settle();
  });

  tearDown(() async {
    await db.close();
    BlobStore.clearTestOverride();
  });

  void expectInOrder(String when) {
    final ts = messages().map((m) => m.timestamp).toList();
    final texts = messages().map((m) => m.text).toList();
    final outOfOrder = [
      for (var i = 1; i < ts.length; i++)
        if (ts[i].isBefore(ts[i - 1])) i,
    ];
    expect(
      outOfOrder,
      isEmpty,
      reason:
          '$when: ${ts.length} messages, out of order at $outOfOrder; '
          'last three ${texts.skip(texts.length < 3 ? 0 : texts.length - 3)}',
    );
    expect(texts.toSet().length, texts.length, reason: '$when: duplicates');
  }

  Future<void> receive(int count) async {
    for (var i = 0; i < count; i++) {
      connector.handleFrameForTest(_queueFrame(1700000000 + i * 60, 'm$i'));
    }
    await settle();
  }

  Future<void> radioSettingsSaved() async {
    await connector.refreshDeviceInfo();
    connector.handleFrameForTest(_selfInfo());
    await settle();
  }

  for (final count in [50, 250]) {
    test(
      '$count messages stay in order after radio settings are saved',
      () async {
        await receive(count);
        expectInOrder('before');
        await radioSettingsSaved();
        expectInOrder('after');
      },
    );
  }

  test('an older page stays in order after radio settings are saved', () async {
    await receive(250);
    connector.channelMessagesForTest.remove(_slot);
    await connector.loadAllChannelMessages(maxChannels: 1);
    expect(messages(), hasLength(200), reason: 'fresh window');
    await connector.loadOlderChannelMessages(_slot);
    expect(messages(), hasLength(250), reason: 'after scrolling up');
    expectInOrder('after scrolling up');
    await radioSettingsSaved();
    expect(messages(), hasLength(250), reason: 'the scrolled-up page is kept');
    expectInOrder('after the save');
  });
}
