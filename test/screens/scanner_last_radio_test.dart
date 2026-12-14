// #1421: the connect screen offers the radio last connected, on any
// transport, with Reconnect and Forget. It connects by itself only when the
// user ticked Reconnect automatically, and then once, at launch. Reconnect is
// off while another connection is in progress.

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/models/last_connection.dart';
import 'package:meshcore_open/screens/scanner_screen.dart';
import 'package:meshcore_open/screens/tcp_screen.dart';
import 'package:meshcore_open/screens/usb_screen.dart';
import 'package:meshcore_open/services/app_settings_service.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:meshcore_open/widgets/last_radio_card.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeConnector extends MeshCoreConnector {
  LastConnection? saved;
  MeshCoreConnectionState fakeState = MeshCoreConnectionState.disconnected;
  bool fakeAutoReconnecting = false;
  bool fakeGaveUp = false;
  List<String> ports = const [];

  String? connectedBleId;
  String? connectedBleName;
  (String, int)? connectedTcp;
  String? connectedUsb;
  int startScanCalls = 0;
  int forgetCalls = 0;
  int bleConnectCalls = 0;
  bool fakeAuto = false;

  @override
  LastConnection? get lastConnection => saved;

  @override
  bool get autoReconnectLastRadio => fakeAuto;

  @override
  Future<void> setAutoReconnectLastRadio(bool value) async {
    fakeAuto = value;
    notifyListeners();
  }

  @override
  Future<void> forgetLastConnection() async {
    forgetCalls++;
    saved = null;
    notifyListeners();
  }

  @override
  MeshCoreConnectionState get state => fakeState;

  @override
  bool get isAutoReconnecting => fakeAutoReconnecting;

  @override
  bool get autoReconnectGaveUp => fakeGaveUp;

  @override
  String? get autoReconnectTargetName => saved?.radioName;

  @override
  Future<void> startScan({
    Duration timeout = const Duration(seconds: 10),
  }) async => startScanCalls++;

  @override
  Future<void> connect(
    BluetoothDevice device, {
    String? displayName,
    Future<String?> Function()? linuxPairingPinProvider,
  }) async {
    bleConnectCalls++;
    connectedBleId = device.remoteId.str;
    connectedBleName = displayName;
  }

  @override
  Future<void> connectTcp({required String host, required int port}) async {
    connectedTcp = (host, port);
  }

  @override
  Future<List<String>> listUsbPorts() async => ports;

  @override
  Future<void> connectUsb({
    required String portName,
    int baudRate = 115200,
  }) async {
    connectedUsb = portName;
  }
}

LastConnection _record(
  MeshCoreTransportType transport, {
  String? deviceId,
  String? host,
  int? port,
}) => LastConnection(
  transport: transport,
  deviceId: deviceId,
  tcpHost: host,
  tcpPort: port,
  radioName: 'Strycher-T096',
  radioPrefix: '5a5a5a5a5a',
  connectedAt: DateTime.utc(2026, 12, 13),
);

Future<AppLocalizations> _pump(
  WidgetTester tester,
  _FakeConnector connector, {
  double textScale = 1.0,
}) async {
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<MeshCoreConnector>.value(value: connector),
        ChangeNotifierProvider<AppSettingsService>(
          create: (_) => AppSettingsService(),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const ScannerScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return AppLocalizations.of(
    tester.element(find.byType(ScannerScreen, skipOffstage: false)),
  );
}

Finder _reconnect(AppLocalizations l10n) => find.descendant(
  of: find.byType(LastRadioCard),
  matching: find.widgetWithText(FilledButton, l10n.lastRadio_reconnect),
);

bool _enabled(WidgetTester tester, AppLocalizations l10n) =>
    tester.widget<FilledButton>(_reconnect(l10n)).onPressed != null;

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 60));
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  testWidgets('no saved radio, no card', (tester) async {
    await _pump(tester, _FakeConnector());
    expect(find.byType(LastRadioCard), findsNothing);
    await _unmount(tester);
  });

  testWidgets('a Bluetooth radio is offered, and Reconnect connects to it', (
    tester,
  ) async {
    final c = _FakeConnector()
      ..saved = _record(
        MeshCoreTransportType.bluetooth,
        deviceId: 'C0:FF:EE:00:00:01',
      );
    final l10n = await _pump(tester, c);

    expect(find.text(l10n.lastRadio_title), findsOneWidget);
    expect(find.text('Strycher-T096'), findsOneWidget);
    expect(_enabled(tester, l10n), isTrue);

    await tester.tap(_reconnect(l10n));
    await tester.pumpAndSettle();
    expect(c.connectedBleId, 'C0:FF:EE:00:00:01');
    expect(c.connectedBleName, 'Strycher-T096');
    expect(c.startScanCalls, 0, reason: 'Reconnect is not a scan');
    await _unmount(tester);
  });

  testWidgets('with Reconnect automatically off, it never connects by itself', (
    tester,
  ) async {
    final c = _FakeConnector()
      ..saved = _record(
        MeshCoreTransportType.bluetooth,
        deviceId: 'C0:FF:EE:00:00:01',
      );
    await _pump(tester, c);
    await tester.pump(const Duration(seconds: 5));

    expect(c.connectedBleId, isNull);
    expect(c.startScanCalls, 0);
    await _unmount(tester);
  });

  testWidgets('Forget removes the card', (tester) async {
    final c = _FakeConnector()
      ..saved = _record(
        MeshCoreTransportType.bluetooth,
        deviceId: 'C0:FF:EE:00:00:01',
      );
    final l10n = await _pump(tester, c);

    await tester.tap(find.text(l10n.lastRadio_forget));
    await tester.pumpAndSettle();
    expect(c.forgetCalls, 1);
    expect(find.byType(LastRadioCard), findsNothing);
    await _unmount(tester);
  });

  for (final busy in [
    MeshCoreConnectionState.connecting,
    MeshCoreConnectionState.disconnecting,
  ]) {
    testWidgets('Reconnect is off while ${busy.name}', (tester) async {
      final c = _FakeConnector()
        ..saved = _record(
          MeshCoreTransportType.bluetooth,
          deviceId: 'C0:FF:EE:00:00:01',
        )
        ..fakeState = busy;
      final l10n = await _pump(tester, c);
      expect(_enabled(tester, l10n), isFalse);
      await _unmount(tester);
    });
  }

  testWidgets('Reconnect is off while auto-reconnect is running', (
    tester,
  ) async {
    final c = _FakeConnector()
      ..saved = _record(
        MeshCoreTransportType.bluetooth,
        deviceId: 'C0:FF:EE:00:00:01',
      )
      ..fakeAutoReconnecting = true;
    final l10n = await _pump(tester, c);
    expect(_enabled(tester, l10n), isFalse);
    await _unmount(tester);
  });

  testWidgets('once auto-reconnect gives up, Reconnect is the one control', (
    tester,
  ) async {
    final c = _FakeConnector()
      ..saved = _record(
        MeshCoreTransportType.bluetooth,
        deviceId: 'C0:FF:EE:00:00:01',
      )
      ..fakeGaveUp = true;
    final l10n = await _pump(tester, c);

    expect(find.text(l10n.scanner_reconnectGaveUp('Strycher-T096')), findsOne);
    expect(find.text(l10n.common_retry), findsNothing);
    expect(_enabled(tester, l10n), isTrue);
    await _unmount(tester);
  });

  testWidgets('with no saved radio, a gave-up retry keeps its Retry', (
    tester,
  ) async {
    final c = _FakeConnector()..fakeGaveUp = true;
    final l10n = await _pump(tester, c);
    expect(find.text(l10n.common_retry), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('a TCP radio reconnects to its saved address', (tester) async {
    final c = _FakeConnector()
      ..saved = _record(
        MeshCoreTransportType.tcp,
        host: '192.0.2.10',
        port: 5000,
      );
    final l10n = await _pump(tester, c);
    expect(find.text('TCP 192.0.2.10:5000'), findsOneWidget);

    await tester.tap(_reconnect(l10n));
    await tester.pumpAndSettle();
    expect(find.byType(TcpScreen), findsOneWidget);
    expect(c.connectedTcp, ('192.0.2.10', 5000));
    await _unmount(tester);
  });

  testWidgets('a USB radio on a plugged-in port reconnects to that port', (
    tester,
  ) async {
    final c = _FakeConnector()
      ..saved = _record(MeshCoreTransportType.usb, deviceId: 'COM13')
      ..ports = ['COM3 - Other - n/a', 'COM13 - USB Serial - VID:PID=239A'];
    final l10n = await _pump(tester, c);
    expect(_enabled(tester, l10n), isTrue);
    expect(find.text(l10n.lastRadio_portMissing('COM13')), findsNothing);

    await tester.tap(_reconnect(l10n));
    await tester.pumpAndSettle();
    expect(find.byType(UsbScreen), findsOneWidget);
    expect(c.connectedUsb, 'COM13');
    await _unmount(tester);
  });

  testWidgets(
    'a USB port that is not plugged in: Reconnect tries, warns, lets you pick',
    (tester) async {
      final c = _FakeConnector()
        ..saved = _record(MeshCoreTransportType.usb, deviceId: 'COM13')
        ..ports = ['COM3 - Other - n/a'];
      final l10n = await _pump(tester, c);

      expect(find.text(l10n.lastRadio_portMissing('COM13')), findsOneWidget);
      expect(_enabled(tester, l10n), isTrue);

      await tester.tap(_reconnect(l10n));
      await tester.pumpAndSettle();
      expect(find.byType(UsbScreen), findsOneWidget);
      expect(
        find.text(l10n.lastRadio_portMissingOnOpen('COM13')),
        findsOneWidget,
      );
      expect(find.textContaining('COM3'), findsWidgets);
      expect(c.connectedUsb, isNull);
      await _unmount(tester);
    },
  );

  testWidgets('plugging the port in clears the not-plugged-in note', (
    tester,
  ) async {
    final c = _FakeConnector()
      ..saved = _record(MeshCoreTransportType.usb, deviceId: 'COM13')
      ..ports = ['COM3 - Other - n/a'];
    final l10n = await _pump(tester, c);
    expect(find.text(l10n.lastRadio_portMissing('COM13')), findsOneWidget);

    c.ports = ['COM3 - Other - n/a', 'COM13 - USB Serial - n/a'];
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    expect(find.text(l10n.lastRadio_portMissing('COM13')), findsNothing);
    await _unmount(tester);
  });

  testWidgets('the checkbox turns Reconnect automatically on and off', (
    tester,
  ) async {
    final c = _FakeConnector()
      ..saved = _record(
        MeshCoreTransportType.bluetooth,
        deviceId: 'C0:FF:EE:00:00:01',
      );
    final l10n = await _pump(tester, c);
    final box = find.widgetWithText(
      CheckboxListTile,
      l10n.lastRadio_autoReconnect,
    );
    expect(tester.widget<CheckboxListTile>(box).value, isFalse);

    await tester.tap(box);
    await tester.pumpAndSettle();
    expect(c.fakeAuto, isTrue);
    expect(tester.widget<CheckboxListTile>(box).value, isTrue);
    expect(c.bleConnectCalls, 0, reason: 'ticking it does not connect now');

    await tester.tap(box);
    await tester.pumpAndSettle();
    expect(c.fakeAuto, isFalse);
    await _unmount(tester);
  });

  testWidgets('with it on, the app reconnects once when it opens', (
    tester,
  ) async {
    final c = _FakeConnector()
      ..saved = _record(
        MeshCoreTransportType.bluetooth,
        deviceId: 'C0:FF:EE:00:00:01',
      )
      ..fakeAuto = true;
    await _pump(tester, c);
    expect(c.bleConnectCalls, 1);
    expect(c.connectedBleId, 'C0:FF:EE:00:00:01');

    // The connect screen coming back (after a failure, say) doesn't retry.
    await tester.pumpWidget(const SizedBox.shrink());
    await _pump(tester, c);
    await tester.pump(const Duration(seconds: 5));
    expect(c.bleConnectCalls, 1);
    await _unmount(tester);
  });

  testWidgets('with it on and the USB port missing, it opens the USB screen '
      'with the warning', (tester) async {
    final c = _FakeConnector()
      ..saved = _record(MeshCoreTransportType.usb, deviceId: 'COM15')
      ..ports = ['COM13 - USB Serial - n/a']
      ..fakeAuto = true;
    final l10n = await _pump(tester, c);

    expect(find.byType(UsbScreen), findsOneWidget);
    expect(
      find.text(l10n.lastRadio_portMissingOnOpen('COM15')),
      findsOneWidget,
    );
    expect(c.connectedUsb, isNull);
    await _unmount(tester);
  });

  testWidgets('large text: the card lays out without overflow', (tester) async {
    tester.view.physicalSize = const Size(360 * 3, 780 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final c = _FakeConnector()
      ..saved = _record(MeshCoreTransportType.usb, deviceId: 'COM13')
      ..ports = const [];
    final l10n = await _pump(tester, c, textScale: 2.0);

    expect(find.text(l10n.lastRadio_portMissing('COM13')), findsOneWidget);
    expect(find.text(l10n.lastRadio_autoReconnect), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _unmount(tester);
  });
}
