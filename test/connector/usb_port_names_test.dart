// #1423: the radio that answered on a USB port is remembered by the port's
// name, across restarts. A name the user gives the port wins over it, and
// clearing that name brings the radio's name back.

import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:meshcore_open/storage/usb_port_name_store.dart';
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

  Future<void> connectUsb(String port, String name) async {
    final c = MeshCoreConnector()..sendFrameOverrideForTest = (_) {};
    c.beginHandshakeForTest(MeshCoreTransportType.usb, usbPortName: port);
    c.handleFrameForTest(_selfInfo(name));
    await settle();
  }

  Future<Map<String, UsbPortName>> afterRestart() async {
    final saved = PrefsManager.instance.getString('usb_port_names');
    SharedPreferences.setMockInitialValues({'usb_port_names': ?saved});
    PrefsManager.reset();
    await PrefsManager.initialize();
    return UsbPortNameStore.load();
  }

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

  test(
    'the radio that answered on a port is remembered after a restart',
    () async {
      await connectUsb('COM13', 'RAK4630');
      await connectUsb('COM15', 'Heltec V3');

      final names = await afterRestart();
      expect(names['COM13']?.lastRadio, 'RAK4630');
      expect(names['COM15']?.lastRadio, 'Heltec V3');
    },
  );

  test('a different radio on the same port replaces the name', () async {
    await connectUsb('COM13', 'RAK4630');
    await connectUsb('COM13', 'T-Echo');

    expect(UsbPortNameStore.load()['COM13']?.lastRadio, 'T-Echo');
  });

  test('an attempt that never reached a radio names nothing', () async {
    final c = MeshCoreConnector()..sendFrameOverrideForTest = (_) {};
    c.beginHandshakeForTest(MeshCoreTransportType.usb, usbPortName: 'COM13');
    await c.disconnect(manual: false);
    await settle();

    expect(UsbPortNameStore.load(), isEmpty);
  });

  test('a TCP connection names no port', () async {
    final c = MeshCoreConnector()..sendFrameOverrideForTest = (_) {};
    c.beginHandshakeForTest(
      MeshCoreTransportType.tcp,
      tcpHost: '192.0.2.10',
      tcpPort: 5000,
    );
    c.handleFrameForTest(_selfInfo('Gateway'));
    await settle();

    expect(UsbPortNameStore.load(), isEmpty);
  });

  test('a user name wins, survives a new radio, and clears back', () async {
    await connectUsb('COM13', 'RAK4630');
    await UsbPortNameStore.setUserName('COM13', '  Desk RAK  ');
    await connectUsb('COM13', 'T-Echo');

    var name = (await afterRestart())['COM13']!;
    expect(name.userName, 'Desk RAK');
    expect(name.lastRadio, 'T-Echo');

    await UsbPortNameStore.setUserName('COM13', '');
    name = UsbPortNameStore.load()['COM13']!;
    expect(name.userName, isNull);
    expect(name.lastRadio, 'T-Echo');
  });

  test('a port with only a user name, cleared, is forgotten', () async {
    await UsbPortNameStore.setUserName('COM20', 'Spare');
    expect(UsbPortNameStore.load()['COM20']?.userName, 'Spare');

    await UsbPortNameStore.setUserName('COM20', ' ');
    expect(UsbPortNameStore.load(), isEmpty);
  });

  test('a rename and a connect at the same moment both land', () async {
    await Future.wait([
      UsbPortNameStore.rememberRadio('COM13', 'RAK4630'),
      UsbPortNameStore.setUserName('COM15', 'Relay'),
    ]);

    final names = UsbPortNameStore.load();
    expect(names['COM13']?.lastRadio, 'RAK4630');
    expect(names['COM15']?.userName, 'Relay');
  });

  test('an unreadable list is empty, not a crash', () async {
    SharedPreferences.setMockInitialValues({'usb_port_names': '{"COM13":'});
    PrefsManager.reset();
    await PrefsManager.initialize();

    expect(UsbPortNameStore.load(), isEmpty);
  });
}
