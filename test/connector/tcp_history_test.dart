// #1422: every TCP address a radio answered on is kept, newest first, with no
// duplicates and at most 10. An attempt that never reached a radio is not
// kept, and the one address saved in settings before this existed carries over.

import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:meshcore_open/storage/tcp_history_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

Uint8List _u32(int v) =>
    Uint8List(4)..buffer.asByteData().setUint32(0, v, Endian.little);

Uint8List _selfInfo(String name) =>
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
          ..add(utf8.encode(name))
          ..addByte(0))
        .toBytes();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late OffbandDatabase db;

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  Future<void> connectTcp(String host, int port, {String name = 'Gw'}) async {
    final c = MeshCoreConnector()..sendFrameOverrideForTest = (_) {};
    c.beginHandshakeForTest(
      MeshCoreTransportType.tcp,
      tcpHost: host,
      tcpPort: port,
    );
    c.handleFrameForTest(_selfInfo(name));
    await settle();
  }

  List<String> addresses() =>
      TcpHistoryStore.load().map((e) => '${e.host}:${e.port}').toList();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    db = OffbandDatabase(NativeDatabase.memory());
    BlobStore.overrideForTest(BlobStore(db));
  });

  tearDown(() async {
    await db.close();
    BlobStore.clearTestOverride();
  });

  test('two addresses connected in turn are both kept, newest first', () async {
    await connectTcp('192.0.2.10', 5000);
    await connectTcp('192.0.2.20', 5000, name: 'Shed');

    expect(addresses(), ['192.0.2.20:5000', '192.0.2.10:5000']);
    expect(TcpHistoryStore.load().first.radioName, 'Shed');
  });

  test('the same address twice is kept once, moved to the top', () async {
    await connectTcp('192.0.2.10', 5000);
    await connectTcp('192.0.2.20', 5000);
    await connectTcp('192.0.2.10', 5000);

    expect(addresses(), ['192.0.2.10:5000', '192.0.2.20:5000']);
  });

  test('a host name in different case is the same address', () async {
    await connectTcp('Radio.Local', 5000);
    await connectTcp('radio.local', 5000);

    expect(addresses(), ['radio.local:5000']);
  });

  test('a different port on the same host is a different address', () async {
    await connectTcp('192.0.2.10', 5000);
    await connectTcp('192.0.2.10', 5001);

    expect(addresses(), ['192.0.2.10:5001', '192.0.2.10:5000']);
  });

  test('an attempt that never reached a radio is not kept', () async {
    final c = MeshCoreConnector()..sendFrameOverrideForTest = (_) {};
    c.beginHandshakeForTest(
      MeshCoreTransportType.tcp,
      tcpHost: '192.0.2.99',
      tcpPort: 4000,
    );
    await c.disconnect(manual: false);
    await settle();

    expect(addresses(), isEmpty);
  });

  test('a Bluetooth or USB connection adds nothing', () async {
    final c = MeshCoreConnector()..sendFrameOverrideForTest = (_) {};
    c.beginHandshakeForTest(MeshCoreTransportType.usb, usbPortName: 'COM13');
    c.handleFrameForTest(_selfInfo('Bench'));
    await settle();

    expect(addresses(), isEmpty);
  });

  test('only the last 10 are kept', () async {
    for (var i = 1; i <= 12; i++) {
      await connectTcp('192.0.2.$i', 5000);
    }

    expect(addresses(), hasLength(TcpHistoryStore.maxEntries));
    expect(addresses().first, '192.0.2.12:5000');
    expect(addresses(), isNot(contains('192.0.2.1:5000')));
    expect(addresses(), isNot(contains('192.0.2.2:5000')));
  });

  test('remove takes out one address', () async {
    await connectTcp('192.0.2.10', 5000);
    await connectTcp('192.0.2.20', 5000);

    await TcpHistoryStore.remove('192.0.2.10', 5000);

    expect(addresses(), ['192.0.2.20:5000']);
  });

  test('the address saved in settings carries over, once', () async {
    await TcpHistoryStore.seedIfEmpty('192.0.2.5', 4403);
    expect(addresses(), ['192.0.2.5:4403']);

    await TcpHistoryStore.remove('192.0.2.5', 4403);
    await TcpHistoryStore.seedIfEmpty('192.0.2.5', 4403);
    expect(addresses(), isEmpty, reason: 'a removed seed does not come back');
  });

  test('no saved address, no seed', () async {
    await TcpHistoryStore.seedIfEmpty('', 0);
    expect(addresses(), isEmpty);
  });

  test('an unreadable list is empty, not a crash', () async {
    SharedPreferences.setMockInitialValues({'tcp_history': '[{"host":'});
    PrefsManager.reset();
    await PrefsManager.initialize();

    expect(TcpHistoryStore.load(), isEmpty);
  });
}
