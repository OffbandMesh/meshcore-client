// #1423: the USB screen shows the last radio seen on each port, or the
// user's name for it, and lets the user name a port.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/screens/usb_screen.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:meshcore_open/storage/usb_port_name_store.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeConnector extends MeshCoreConnector {
  MeshCoreConnectionState fakeState = MeshCoreConnectionState.disconnected;

  @override
  MeshCoreConnectionState get state => fakeState;

  @override
  MeshCoreTransportType get activeTransport => MeshCoreTransportType.usb;

  @override
  Future<List<String>> listUsbPorts() async => const [
    'COM3 - Bluetooth Link - n/a',
    'COM13 - USB Serial Device - USB VID:PID=239A:8029',
  ];
}

Future<AppLocalizations> _pump(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
  _FakeConnector? connector,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  PrefsManager.reset();
  await PrefsManager.initialize();
  await tester.pumpWidget(
    ChangeNotifierProvider<MeshCoreConnector>.value(
      value: connector ?? _FakeConnector(),
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const UsbScreen(),
      ),
    ),
  );
  if (connector?.fakeState == MeshCoreConnectionState.connecting) {
    // The connecting spinner never settles.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  } else {
    await tester.pumpAndSettle();
  }
  return AppLocalizations.of(tester.element(find.byType(UsbScreen)));
}

String _names(Map<String, Map<String, String>> names) => jsonEncode(names);

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 3));
}

void main() {
  testWidgets('a port shows the radio last seen on it', (tester) async {
    final l10n = await _pump(
      tester,
      prefs: {
        'usb_port_names': _names({
          'COM13': {'last_radio': 'RAK4630'},
        }),
      },
    );

    expect(find.text('USB Serial Device'), findsOneWidget);
    expect(find.text('COM13 · ${l10n.usbPort_lastSeen('RAK4630')}'), findsOne);
    expect(find.textContaining(l10n.usbPort_lastSeen('')), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('a radio named like the port description is not shown twice', (
    tester,
  ) async {
    final l10n = await _pump(
      tester,
      prefs: {
        'usb_port_names': _names({
          'COM13': {'last_radio': 'USB Serial Device'},
        }),
      },
    );

    expect(find.text('USB Serial Device'), findsOneWidget);
    expect(find.text('COM13'), findsOneWidget);
    expect(find.textContaining(l10n.usbPort_lastSeen('')), findsNothing);
    await _unmount(tester);
  });

  testWidgets('the pencil is off while connecting', (tester) async {
    final c = _FakeConnector()..fakeState = MeshCoreConnectionState.connecting;
    final l10n = await _pump(tester, connector: c);

    final pencil = find.ancestor(
      of: find.byTooltip(l10n.usbPort_rename('COM13')),
      matching: find.byType(IconButton),
    );
    expect(tester.widget<IconButton>(pencil).onPressed, isNull);
    c.fakeState = MeshCoreConnectionState.disconnected;
    await _unmount(tester);
  });

  testWidgets('a port the user named shows that name instead', (tester) async {
    final l10n = await _pump(
      tester,
      prefs: {
        'usb_port_names': _names({
          'COM13': {'last_radio': 'RAK4630', 'user_name': 'Desk RAK'},
        }),
      },
    );

    expect(find.text('Desk RAK'), findsOneWidget);
    expect(find.text('COM13'), findsOneWidget);
    expect(find.textContaining(l10n.usbPort_lastSeen('')), findsNothing);
    await _unmount(tester);
  });

  testWidgets('a port can be named, and the name sticks', (tester) async {
    final l10n = await _pump(tester);

    await tester.tap(find.byTooltip(l10n.usbPort_rename('COM13')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Desk RAK');
    await tester.tap(find.text(l10n.common_save));
    await tester.pumpAndSettle();

    expect(find.text('Desk RAK'), findsOneWidget);
    expect(UsbPortNameStore.load()['COM13']?.userName, 'Desk RAK');
    await _unmount(tester);
  });

  testWidgets('clearing a name brings the last radio back', (tester) async {
    final l10n = await _pump(
      tester,
      prefs: {
        'usb_port_names': _names({
          'COM13': {'last_radio': 'RAK4630', 'user_name': 'Desk RAK'},
        }),
      },
    );

    await tester.tap(find.byTooltip(l10n.usbPort_rename('COM13')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.common_clear));
    await tester.pumpAndSettle();

    expect(find.text('Desk RAK'), findsNothing);
    expect(find.text('COM13 · ${l10n.usbPort_lastSeen('RAK4630')}'), findsOne);
    final stored = UsbPortNameStore.load()['COM13']!;
    expect(stored.userName, isNull);
    expect(stored.lastRadio, 'RAK4630');
    await _unmount(tester);
  });

  testWidgets('cancel changes nothing', (tester) async {
    final l10n = await _pump(tester);

    await tester.tap(find.byTooltip(l10n.usbPort_rename('COM13')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Nope');
    await tester.tap(find.text(l10n.common_cancel));
    await tester.pumpAndSettle();

    expect(find.text('Nope'), findsNothing);
    expect(UsbPortNameStore.load(), isEmpty);
    await _unmount(tester);
  });
}
