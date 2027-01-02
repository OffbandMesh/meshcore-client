// #1468: Experimental on iOS. App Store guideline 2.5.19 bars hidden
// features, so iOS gets a visible switch in App Settings instead of the
// 7-tap unlock, and the section then shows like on every other platform.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/screens/settings_screen.dart';
import 'package:meshcore_open/services/app_settings_service.dart';
import 'package:meshcore_open/services/translation_service.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:meshcore_open/utils/platform_info.dart';
import 'package:meshcore_open/widgets/storage_reclaim_card.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late OffbandDatabase db;
  late MeshCoreConnector connector;
  late AppSettingsService settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    db = OffbandDatabase(NativeDatabase.memory());
    BlobStore.overrideForTest(BlobStore(db));
    connector = MeshCoreConnector();
    connector.sendFrameOverrideForTest = (_) {};
    settings = AppSettingsService();
  });

  tearDown(() async {
    PlatformInfo.debugIsIOSOverride = null;
    BlobStore.clearTestOverride();
    await db.close();
  });

  const showLabel = 'Show Experimental settings';

  Future<void> pumpSettings(WidgetTester tester, {required bool iOS}) async {
    PlatformInfo.debugIsIOSOverride = iOS;
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(value: connector),
          ChangeNotifierProvider<AppSettingsService>.value(value: settings),
          ChangeNotifierProvider(create: (_) => TranslationService(settings)),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openPane(WidgetTester tester, String title) async {
    await tester.scrollUntilVisible(find.text(title), 200);
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) async {
    await tester.pageBack();
    await tester.pumpAndSettle();
  }

  Finder showSwitch() => find.widgetWithText(SwitchListTile, showLabel);

  // An open pane sits on the category list, and a pane can hold horizontal
  // scrollers of its own, so take the last vertical one: the pane's list.
  Finder paneList() => find
      .byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      )
      .last;

  // Scrolled into view is not enough to tap: the tile's centre must be on
  // screen too, wherever other App Settings cards push it (#1488 added one).
  Future<void> scrollPane(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(finder, 200, scrollable: paneList());
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapBuildRow(WidgetTester tester, int times) async {
    await openPane(tester, 'Device Info');
    await scrollPane(tester, find.text('Build'));
    for (var i = 0; i < times; i++) {
      await tester.tap(find.text('Build'));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
    await back(tester);
  }

  group('iOS', () {
    testWidgets('App Settings shows the switch, off, and no section', (
      tester,
    ) async {
      await pumpSettings(tester, iOS: true);
      expect(find.text('Experimental'), findsNothing);
      await openPane(tester, 'App Settings');
      await scrollPane(tester, showSwitch());
      expect(tester.widget<SwitchListTile>(showSwitch()).value, isFalse);
      expect(find.text('Features still being tested'), findsOneWidget);
    });

    testWidgets('turning it on shows the Experimental section', (tester) async {
      await pumpSettings(tester, iOS: true);
      await openPane(tester, 'App Settings');
      await scrollPane(tester, showSwitch());
      await tester.tap(showSwitch());
      await tester.pumpAndSettle();
      expect(settings.settings.experimentalUnlocked, isTrue);
      await back(tester);
      await tester.scrollUntilVisible(find.text('Experimental'), 200);
      expect(find.text('Experimental'), findsOneWidget);
    });

    testWidgets('turning it off also turns the experimental features off', (
      tester,
    ) async {
      await settings.setExperimentalUnlocked(true);
      await settings.setCoreScopeObserverCountEnabled(true);
      await pumpSettings(tester, iOS: true);
      await openPane(tester, 'App Settings');
      await scrollPane(tester, showSwitch());
      expect(tester.widget<SwitchListTile>(showSwitch()).value, isTrue);
      await tester.tap(showSwitch());
      await tester.pumpAndSettle();
      expect(settings.settings.experimentalUnlocked, isFalse);
      expect(settings.settings.coreScopeObserverCountEnabled, isFalse);
    });

    testWidgets('Disable hides the section and turns the switch off', (
      tester,
    ) async {
      await settings.setExperimentalUnlocked(true);
      await pumpSettings(tester, iOS: true);
      await openPane(tester, 'Experimental');
      // The 7-tap unlock does not exist on iOS, so the row must not offer it.
      expect(find.textContaining('7 taps'), findsNothing);
      await scrollPane(tester, find.text('Disable experimental features'));
      await tester.tap(find.text('Disable experimental features'));
      await tester.pumpAndSettle();
      expect(settings.settings.experimentalUnlocked, isFalse);
    });

    testWidgets('seven taps on Build do nothing', (tester) async {
      await pumpSettings(tester, iOS: true);
      await tapBuildRow(tester, 7);
      expect(settings.settings.experimentalUnlocked, isFalse);
      expect(find.text('Experimental'), findsNothing);
    });
  });

  group('not iOS', () {
    testWidgets('App Settings has no switch', (tester) async {
      await pumpSettings(tester, iOS: false);
      await openPane(tester, 'App Settings');
      // The pane is lazy: reach its last card, where iOS puts the switch,
      // then pull further so anything after it would be built too.
      await scrollPane(tester, find.byType(StorageReclaimCard));
      await tester.drag(paneList(), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(find.byType(StorageReclaimCard), findsOneWidget);
      expect(find.text(showLabel), findsNothing);
    });

    testWidgets('seven taps on Build still unlock the section', (tester) async {
      await pumpSettings(tester, iOS: false);
      await tapBuildRow(tester, 7);
      expect(settings.settings.experimentalUnlocked, isTrue);
      await tester.scrollUntilVisible(find.text('Experimental'), 200);
      expect(find.text('Experimental'), findsOneWidget);
    });
  });
}
