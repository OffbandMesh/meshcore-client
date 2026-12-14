// #1422: the TCP screen lists the addresses connected to before, newest first.
// Tapping one connects to it; its remove button takes it off the list.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/screens/tcp_screen.dart';
import 'package:meshcore_open/services/app_settings_service.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:meshcore_open/storage/tcp_history_store.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeConnector extends MeshCoreConnector {
  (String, int)? connected;
  MeshCoreConnectionState fakeState = MeshCoreConnectionState.disconnected;

  @override
  MeshCoreConnectionState get state => fakeState;

  @override
  MeshCoreTransportType get activeTransport => MeshCoreTransportType.tcp;

  @override
  Future<void> connectTcp({required String host, required int port}) async {
    connected = (host, port);
  }
}

String _history(List<(String, int, String)> entries) => jsonEncode([
  for (final (host, port, name) in entries)
    {
      'host': host,
      'port': port,
      'radio_name': name,
      'connected_at': '2026-12-13T00:00:00Z',
    },
]);

Future<AppLocalizations> _pump(
  WidgetTester tester,
  _FakeConnector connector, {
  Map<String, Object> prefs = const {},
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  PrefsManager.reset();
  await PrefsManager.initialize();
  // As main() does before the first screen.
  final settings = AppSettingsService();
  await settings.loadSettings();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<MeshCoreConnector>.value(value: connector),
        ChangeNotifierProvider<AppSettingsService>.value(value: settings),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const TcpScreen(),
      ),
    ),
  );
  if (connector.state == MeshCoreConnectionState.connecting) {
    // The connecting spinner never settles.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  } else {
    await tester.pumpAndSettle();
  }
  return AppLocalizations.of(tester.element(find.byType(TcpScreen)));
}

void main() {
  testWidgets('no history, no list', (tester) async {
    final l10n = await _pump(tester, _FakeConnector());
    expect(find.text(l10n.tcpHistory_title), findsNothing);
  });

  testWidgets('lists addresses newest first, with the radio name', (
    tester,
  ) async {
    final l10n = await _pump(
      tester,
      _FakeConnector(),
      prefs: {
        'tcp_history': _history([
          ('192.0.2.20', 5000, 'Shed'),
          ('192.0.2.10', 5000, 'Gateway'),
        ]),
      },
    );

    expect(find.text(l10n.tcpHistory_title), findsOneWidget);
    final newer = tester.getTopLeft(find.text('192.0.2.20:5000'));
    final older = tester.getTopLeft(find.text('192.0.2.10:5000'));
    expect(newer.dy, lessThan(older.dy));
    expect(find.text('Shed'), findsOneWidget);
  });

  testWidgets('tapping an address connects to it', (tester) async {
    final c = _FakeConnector();
    await _pump(
      tester,
      c,
      prefs: {
        'tcp_history': _history([('192.0.2.20', 5000, 'Shed')]),
      },
    );

    await tester.tap(find.text('192.0.2.20:5000'));
    await tester.pumpAndSettle();
    expect(c.connected, ('192.0.2.20', 5000));
  });

  testWidgets('remove takes one address off the list, and it stays off', (
    tester,
  ) async {
    final l10n = await _pump(
      tester,
      _FakeConnector(),
      prefs: {
        'tcp_history': _history([
          ('192.0.2.20', 5000, 'Shed'),
          ('192.0.2.10', 5000, 'Gateway'),
        ]),
      },
    );

    await tester.tap(find.byTooltip(l10n.tcpHistory_remove('192.0.2.20:5000')));
    await tester.pumpAndSettle();

    expect(find.text('192.0.2.20:5000'), findsNothing);
    expect(find.text('192.0.2.10:5000'), findsOneWidget);
    expect(TcpHistoryStore.load().map((e) => e.host), ['192.0.2.10']);
  });

  testWidgets('while connecting, rows and their remove buttons are off', (
    tester,
  ) async {
    final c = _FakeConnector()..fakeState = MeshCoreConnectionState.connecting;
    final l10n = await _pump(
      tester,
      c,
      prefs: {
        'tcp_history': _history([('192.0.2.20', 5000, 'Shed')]),
      },
    );

    final remove = find.byTooltip(l10n.tcpHistory_remove('192.0.2.20:5000'));
    expect(
      tester
          .widget<IconButton>(
            find.ancestor(of: remove, matching: find.byType(IconButton)),
          )
          .onPressed,
      isNull,
    );
    await tester.tap(find.text('192.0.2.20:5000'), warnIfMissed: false);
    await tester.pump();
    expect(c.connected, isNull);
    expect(TcpHistoryStore.load(), hasLength(1));
    c.fakeState = MeshCoreConnectionState.disconnected;
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('the address saved before history existed is listed', (
    tester,
  ) async {
    final l10n = await _pump(
      tester,
      _FakeConnector(),
      prefs: {
        'app_settings': jsonEncode({
          'tcp_server_address': '192.0.2.5',
          'tcp_server_port': 4403,
        }),
      },
    );

    expect(find.text(l10n.tcpHistory_title), findsOneWidget);
    expect(find.text('192.0.2.5:4403'), findsOneWidget);
  });
}
