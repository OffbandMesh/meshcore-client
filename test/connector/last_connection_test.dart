// #1421: the radio last connected is saved once it answers with its identity,
// so a fresh launch (a new connector) can offer it again, whatever the
// transport. A failed attempt never replaces it.

import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/models/last_connection.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

Uint8List _u32(int v) =>
    Uint8List(4)..buffer.asByteData().setUint32(0, v, Endian.little);

Uint8List _selfInfo({required int keyByte, required String name}) =>
    (BytesBuilder()
          ..addByte(respCodeSelfInfo)
          ..addByte(advTypeChat)
          ..addByte(20)
          ..addByte(22)
          ..add(List<int>.filled(pubKeySize, keyByte))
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

  /// A fresh launch: a new connector reading what the last one saved.
  LastConnection? afterRestart() => MeshCoreConnector().lastConnection;

  Future<MeshCoreConnector> connectAndAnswer(
    MeshCoreTransportType transport, {
    String? bleDeviceId,
    String? tcpHost,
    int? tcpPort,
    String? usbPortName,
    int keyByte = 0x5A,
    String name = 'Strycher-T096',
  }) async {
    final c = MeshCoreConnector()..sendFrameOverrideForTest = (_) {};
    c.beginHandshakeForTest(
      transport,
      bleDeviceId: bleDeviceId,
      tcpHost: tcpHost,
      tcpPort: tcpPort,
      usbPortName: usbPortName,
    );
    c.handleFrameForTest(_selfInfo(keyByte: keyByte, name: name));
    await settle();
    return c;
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

  test('nothing is offered before any radio has connected', () {
    expect(afterRestart(), isNull);
  });

  test('a Bluetooth radio that answered is offered after a restart', () async {
    await connectAndAnswer(
      MeshCoreTransportType.bluetooth,
      bleDeviceId: 'C0:FF:EE:00:00:01',
    );

    final saved = afterRestart();
    expect(saved, isNotNull);
    expect(saved!.transport, MeshCoreTransportType.bluetooth);
    expect(saved.deviceId, 'C0:FF:EE:00:00:01');
    expect(saved.radioName, 'Strycher-T096');
    expect(saved.radioPrefix, '5a5a5a5a5a');
  });

  test('a TCP radio is offered with its host and port', () async {
    await connectAndAnswer(
      MeshCoreTransportType.tcp,
      tcpHost: '192.0.2.10',
      tcpPort: 5000,
    );

    final saved = afterRestart()!;
    expect(saved.transport, MeshCoreTransportType.tcp);
    expect(saved.tcpHost, '192.0.2.10');
    expect(saved.tcpPort, 5000);
    expect(saved.deviceId, isNull);
  });

  test('a USB radio is offered with its port', () async {
    await connectAndAnswer(MeshCoreTransportType.usb, usbPortName: 'COM13');

    final saved = afterRestart()!;
    expect(saved.transport, MeshCoreTransportType.usb);
    expect(saved.deviceId, 'COM13');
  });

  test('the most recent connection wins, across transports', () async {
    await connectAndAnswer(
      MeshCoreTransportType.bluetooth,
      bleDeviceId: 'C0:FF:EE:00:00:01',
    );
    await connectAndAnswer(
      MeshCoreTransportType.usb,
      usbPortName: 'COM13',
      keyByte: 0x11,
      name: 'Bench RAK',
    );

    final saved = afterRestart()!;
    expect(saved.transport, MeshCoreTransportType.usb);
    expect(saved.radioName, 'Bench RAK');
  });

  test('an attempt that never reached a radio keeps the old one', () async {
    await connectAndAnswer(
      MeshCoreTransportType.bluetooth,
      bleDeviceId: 'C0:FF:EE:00:00:01',
    );

    final failed = MeshCoreConnector()..sendFrameOverrideForTest = (_) {};
    failed.beginHandshakeForTest(
      MeshCoreTransportType.tcp,
      tcpHost: '192.0.2.99',
      tcpPort: 4000,
    );
    await failed.disconnect(manual: false);
    await settle();

    final saved = afterRestart()!;
    expect(saved.transport, MeshCoreTransportType.bluetooth);
    expect(saved.deviceId, 'C0:FF:EE:00:00:01');
  });

  test('Forget removes the offer, and it stays gone', () async {
    final c = await connectAndAnswer(
      MeshCoreTransportType.bluetooth,
      bleDeviceId: 'C0:FF:EE:00:00:01',
    );
    await c.forgetLastConnection();

    expect(c.lastConnection, isNull);
    expect(afterRestart(), isNull);
  });

  test('Forget right after a connect is not undone by its save', () async {
    final c = MeshCoreConnector()..sendFrameOverrideForTest = (_) {};
    c.beginHandshakeForTest(
      MeshCoreTransportType.bluetooth,
      bleDeviceId: 'C0:FF:EE:00:00:01',
    );
    c.handleFrameForTest(_selfInfo(keyByte: 0x5A, name: 'Strycher-T096'));
    // No settle: the save is still queued when Forget runs.
    await c.forgetLastConnection();
    await settle();

    expect(afterRestart(), isNull);
  });

  test(
    'a read before storage is ready does not hide the saved radio',
    () async {
      await connectAndAnswer(
        MeshCoreTransportType.bluetooth,
        bleDeviceId: 'C0:FF:EE:00:00:01',
      );
      final saved = PrefsManager.instance.getString('last_connection');
      SharedPreferences.setMockInitialValues({'last_connection': saved!});
      PrefsManager.reset();

      final c = MeshCoreConnector();
      expect(c.lastConnection, isNull);

      await PrefsManager.initialize();
      expect(c.lastConnection?.deviceId, 'C0:FF:EE:00:00:01');
    },
  );

  test(
    'Reconnect automatically is off until turned on, and persists',
    () async {
      expect(MeshCoreConnector().autoReconnectLastRadio, isFalse);

      await MeshCoreConnector().setAutoReconnectLastRadio(true);
      expect(MeshCoreConnector().autoReconnectLastRadio, isTrue);

      await MeshCoreConnector().setAutoReconnectLastRadio(false);
      expect(MeshCoreConnector().autoReconnectLastRadio, isFalse);
    },
  );

  test('the launch attempt is offered once, only when on and saved', () async {
    expect(MeshCoreConnector().takeLaunchReconnect(), isFalse, reason: 'off');

    await MeshCoreConnector().setAutoReconnectLastRadio(true);
    expect(
      MeshCoreConnector().takeLaunchReconnect(),
      isFalse,
      reason: 'no radio saved',
    );

    await connectAndAnswer(
      MeshCoreTransportType.bluetooth,
      bleDeviceId: 'C0:FF:EE:00:00:01',
    );
    final launched = MeshCoreConnector();
    expect(launched.takeLaunchReconnect(), isTrue);
    expect(launched.takeLaunchReconnect(), isFalse, reason: 'once per run');
  });

  test('a radio with no name is offered by its key prefix', () async {
    await connectAndAnswer(
      MeshCoreTransportType.bluetooth,
      bleDeviceId: 'C0:FF:EE:00:00:01',
      name: '',
    );

    expect(afterRestart()!.radioName, '5a5a5a5a5a');
  });

  test('factory reset with app data deleted forgets that radio', () async {
    final c = await connectAndAnswer(
      MeshCoreTransportType.bluetooth,
      bleDeviceId: 'C0:FF:EE:00:00:01',
    );

    expect(await c.factoryResetDevice(deleteAppData: true), isNull);

    expect(afterRestart(), isNull);
  });

  test('factory reset that keeps app data keeps the offer', () async {
    final c = await connectAndAnswer(
      MeshCoreTransportType.bluetooth,
      bleDeviceId: 'C0:FF:EE:00:00:01',
    );

    expect(await c.factoryResetDevice(deleteAppData: false), isNull);

    expect(afterRestart(), isNotNull);
  });

  test('an unreadable saved record offers nothing rather than guessing', () {
    SharedPreferences.setMockInitialValues({'last_connection': '{"trans'});
    PrefsManager.reset();
    return PrefsManager.initialize().then((_) {
      expect(afterRestart(), isNull);
    });
  });

  test('a record missing its endpoint offers nothing', () async {
    SharedPreferences.setMockInitialValues({
      'last_connection': jsonEncode({
        'transport': 'tcp',
        'radio_name': 'Somebody',
        'radio_prefix': 'abcdef0123',
        'connected_at': '2026-12-13T00:00:00Z',
      }),
    });
    PrefsManager.reset();
    await PrefsManager.initialize();

    expect(afterRestart(), isNull);
  });
}
