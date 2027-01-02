import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/services/ui_view_state_service.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:meshcore_open/widgets/app_destination.dart';
import 'package:meshcore_open/widgets/app_shell.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// #1381: the side panel footer put "Disconnect" and "Settings" as text in two
// halves of a 300 pt panel, and a large text size broke the word mid-way
// ("Disconne / ct" on an iPhone). The footer is icons only now; the labels
// live on as tooltips, which is also what a screen reader is given.

final _panel = find.byWidgetPredicate(
  (w) => w.runtimeType.toString() == '_NavPanel',
);

/// The phone's overlay drawer, or the panel pinned beside the body on a wide
/// screen. Both build the same footer.
Future<AppLocalizations> _pump(
  WidgetTester tester,
  Locale locale, {
  bool wide = false,
  VoidCallback? onDisconnect,
  VoidCallback? onSettings,
}) async {
  tester.view.physicalSize = Size(wide ? 1000 : 411, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final ui = UiViewStateService();
  if (wide) ui.setNavDrawerPinned(true);
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: ui,
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.8)),
          child: child!,
        ),
        home: AppShell(
          isTopLevel: true,
          selected: AppDestination.contacts,
          onDestinationSelected: (_) {},
          onDisconnect: onDisconnect ?? () {},
          onSettings: onSettings ?? () {},
          body: const Text('SHELL'),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (!wide) {
    tester
        .state<ScaffoldState>(
          find
              .descendant(
                of: find.byType(AppShell),
                matching: find.byType(Scaffold),
              )
              .first,
        )
        .openDrawer();
    await tester.pumpAndSettle();
  }
  expect(_panel, findsOneWidget);
  return AppLocalizations.of(tester.element(_panel));
}

Finder _button(String label) => find.ancestor(
  of: find.descendant(of: _panel, matching: find.byTooltip(label)),
  matching: find.byType(IconButton),
);

/// The colour the icon glyph is actually painted in.
Color? _glyphColor(WidgetTester tester, Finder button) {
  final glyph = tester.widget<RichText>(
    find.descendant(of: button, matching: find.byType(RichText)).first,
  );
  return glyph.text.style?.color;
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  for (final wide in [false, true]) {
    for (final locale in const [Locale('en'), Locale('de'), Locale('hu')]) {
      final where = wide ? 'pinned panel' : 'drawer';
      testWidgets('$where footer draws no label text at 1.8x ($locale)', (
        tester,
      ) async {
        final l10n = await _pump(tester, locale, wide: wide);
        for (final label in [l10n.common_disconnect, l10n.settings_title]) {
          expect(
            find.descendant(of: _panel, matching: find.text(label)),
            findsNothing,
            reason: '"$label" drawn as text can break mid-word',
          );
          expect(_button(label), findsOneWidget, reason: label);
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('each button tells a screen reader what it does', (tester) async {
    final handle = tester.ensureSemantics();
    final l10n = await _pump(tester, const Locale('en'));
    for (final label in [l10n.common_disconnect, l10n.settings_title]) {
      expect(
        tester.getSemantics(_button(label)),
        isSemantics(
          tooltip: label,
          isButton: true,
          isEnabled: true,
          hasTapAction: true,
        ),
        reason: label,
      );
    }
    handle.dispose();
  });

  testWidgets('Disconnect is the red logout icon, Settings the gear', (
    tester,
  ) async {
    final l10n = await _pump(tester, const Locale('en'));
    final disconnect = _button(l10n.common_disconnect);
    final settings = _button(l10n.settings_title);
    expect(
      find.descendant(of: disconnect, matching: find.byIcon(Icons.logout)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: settings, matching: find.byIcon(Icons.settings)),
      findsOneWidget,
    );
    final scheme = Theme.of(tester.element(disconnect)).colorScheme;
    expect(_glyphColor(tester, disconnect), scheme.error);
    expect(_glyphColor(tester, settings), isNot(scheme.error));
  });

  testWidgets('both buttons still act', (tester) async {
    var disconnected = 0;
    var settings = 0;
    final l10n = await _pump(
      tester,
      const Locale('en'),
      onDisconnect: () => disconnected++,
      onSettings: () => settings++,
    );
    await tester.tap(_button(l10n.common_disconnect));
    await tester.pump();
    await tester.tap(_button(l10n.settings_title));
    await tester.pump();
    expect(disconnected, 1);
    expect(settings, 1);
  });
}
