import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/widgets/app_destination.dart';
import 'package:meshcore_open/widgets/quick_switch_bar.dart';

/// The tab order, and the fact that it is written down once (#1467).
///
/// It used to be a bare integer in six screens and four test files, so moving
/// a tab meant editing a dozen numbers correctly. The enum's declaration
/// order is now the bar's order, and these pin both.
void main() {
  Future<void> pumpBar(
    WidgetTester t, {
    AppDestination selected = AppDestination.dms,
    ValueChanged<AppDestination>? onSelected,
  }) async {
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: const SizedBox.expand(),
          bottomNavigationBar: QuickSwitchBar(
            selected: selected,
            onDestinationSelected: onSelected ?? (_) {},
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  test('the two surfaces that carry unread badges sit together', () {
    expect(AppDestination.values, [
      AppDestination.dms,
      AppDestination.channels,
      AppDestination.contacts,
      AppDestination.map,
    ]);
  });

  testWidgets('the bar shows the destinations in that order', (t) async {
    await pumpBar(t);

    final labels = t
        .widgetList<NavigationDestination>(find.byType(NavigationDestination))
        .map((d) => d.label)
        .toList();

    expect(labels, ['DMs', 'Channels', 'Contacts', 'Map']);
  });

  testWidgets('every destination in the enum reaches the bar', (t) async {
    await pumpBar(t);

    expect(
      find.byType(NavigationDestination),
      findsNWidgets(AppDestination.values.length),
      reason: 'a destination added to the enum appears without further work',
    );
  });

  testWidgets('choosing a tab reports the destination, not a number', (
    t,
  ) async {
    final chosen = <AppDestination>[];
    await pumpBar(t, onSelected: chosen.add);

    await t.tap(find.text('Contacts'));
    await t.pumpAndSettle();

    expect(chosen, [AppDestination.contacts]);
  });

  testWidgets('the selected tab is the one the screen names', (t) async {
    await pumpBar(t, selected: AppDestination.contacts);

    final bar = t.widget<NavigationBar>(find.byType(NavigationBar));
    expect(
      bar.selectedIndex,
      AppDestination.values.indexOf(AppDestination.contacts),
    );
  });
}
