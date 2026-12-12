import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/offband_capability_advert.dart';
import 'package:meshcore_open/connector/offband_device_ui.dart';
import 'package:meshcore_open/connector/offband_dm_intro.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/screens/dms_screen.dart';
import 'package:meshcore_open/services/app_settings_service.dart';
import 'package:meshcore_open/services/block_service.dart';
import 'package:meshcore_open/services/chat_text_scale_service.dart';
import 'package:meshcore_open/services/region_scope_banner_service.dart';
import 'package:meshcore_open/services/translation_service.dart';
import 'package:meshcore_open/services/ui_view_state_service.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:meshcore_open/widgets/intro_request_banner_host.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// #1410: the dot is quiet and the Android notification is gone once swiped,
/// so a request that arrived while the user was on another screen was still
/// something they had to go and look for. Owner: *"I did not see a pop-up like
/// I do for new messages on notifying channels"*.
void main() {
  late OffbandDatabase db;
  late MeshCoreConnector connector;
  late List<List<int>> sent;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    db = OffbandDatabase(NativeDatabase.memory());
    BlobStore.overrideForTest(BlobStore(db));

    sent = [];
    connector = MeshCoreConnector();
    connector.sendFrameOverrideForTest = (d) => sent.add(d.toList());
    connector.setSelfPublicKeyForTest(
      Uint8List.fromList(List<int>.filled(32, 0xAA)),
    );
    connector.wireMessageStoreForTest();
    connector.setConnectedForTest();
  });

  tearDown(() async {
    connector.dispose();
    BlobStore.clearTestOverride();
    await db.close();
  });

  List<int> inbound(int fill, String name, {int held = 1}) => [
    respCodeOffbandDeviceUi,
    offbandUiIntroInbound,
    ...List<int>.filled(32, fill),
    held,
    name.length,
    ...name.codeUnits,
  ];

  void advertiseAndOptIn() {
    connector.handleFrameForTest(
      Uint8List.fromList([
        cmdOffbandDeviceUi,
        offbandUiInfoGet,
        offbandInfoTagDmIntro,
        0x00,
      ]),
    );
    connector.handleFrameForTest([
      cmdOffbandDeviceUi,
      offbandUiDmIntroGet,
      DmIntroMode.ask.stored,
      0x00,
    ]);
    connector.handleFrameForTest([
      cmdOffbandDeviceUi,
      offbandUiDmIntroSet,
      DmIntroMode.ask.stored,
      0x01,
    ]);
  }

  /// The host wrapping an ordinary screen, as it wraps the home route.
  Future<void> pumpApp(WidgetTester t) async {
    final settings = AppSettingsService();
    await t.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(value: connector),
          ChangeNotifierProvider(create: (_) => settings),
          ChangeNotifierProvider(create: (_) => BlockService()),
          ChangeNotifierProvider(create: (_) => ChatTextScaleService()),
          ChangeNotifierProvider(create: (_) => TranslationService(settings)),
          ChangeNotifierProvider(create: (_) => UiViewStateService()),
          ChangeNotifierProvider(create: (_) => RegionScopeBannerService()),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const IntroRequestBannerHost(
            child: Scaffold(body: Text('somewhere else')),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  group('the banner', () {
    testWidgets('names the sender of a request that just arrived', (t) async {
      await pumpApp(t);
      expect(find.textContaining('wants to message you'), findsNothing);

      advertiseAndOptIn();
      connector.handleFrameForTest(inbound(0x7A, 'Mallory'));
      await t.pumpAndSettle();

      expect(find.text('Mallory wants to message you'), findsOneWidget);
      expect(find.text('View'), findsOneWidget);
    });

    testWidgets('several at once is one banner, counted', (t) async {
      // The toast replaces whatever is on screen, so one per sender would mean
      // only the last was ever read.
      await pumpApp(t);

      advertiseAndOptIn();
      connector.handleFrameForTest(inbound(0x11, 'Alice'));
      connector.handleFrameForTest(inbound(0x22, 'Bob'));
      await t.pumpAndSettle();

      expect(find.text('2 people want to message you'), findsOneWidget);
      expect(find.textContaining('Alice'), findsNothing);
    });

    testWidgets('View opens DMs and takes the banner away', (t) async {
      await pumpApp(t);
      advertiseAndOptIn();
      connector.handleFrameForTest(inbound(0x7A, 'Mallory'));
      await t.pumpAndSettle();

      await t.tap(find.text('View'));
      await t.pumpAndSettle();

      expect(find.byType(DmsScreen), findsOneWidget);
      expect(
        find.text('Mallory wants to message you'),
        findsOneWidget,
        reason: 'the request row on the DMs screen, not the banner',
      );
      expect(find.text('View'), findsNothing, reason: 'the banner is gone');
    });

    testWidgets('a sender already seen does not banner again', (t) async {
      // The radio re-offers every sender it still holds after a full sync, so
      // without this every reconnect would put the same stranger back on
      // screen as news.
      await pumpApp(t);
      advertiseAndOptIn();
      connector.handleFrameForTest(inbound(0x7A, 'Mallory'));
      await t.pumpAndSettle();
      expect(find.text('Mallory wants to message you'), findsOneWidget);

      // Let the first banner go, then let the radio re-offer the same sender.
      await t.pump(const Duration(seconds: 6));
      await t.pumpAndSettle();
      expect(find.text('Mallory wants to message you'), findsNothing);

      connector.handleFrameForTest(inbound(0x7A, 'Mallory'));
      await t.pumpAndSettle();
      expect(find.text('Mallory wants to message you'), findsNothing);
    });

    testWidgets('a request that cleared while away is not shown on return', (
      t,
    ) async {
      // Nothing can be shown while the app has no frames, so a request that
      // arrived and then ended in that window must not surface as news.
      advertiseAndOptIn();
      connector.handleFrameForTest(inbound(0x7A, 'Mallory'));
      connector.handleFrameForTest(inbound(0x7A, '', held: 0));

      await pumpApp(t);
      expect(find.textContaining('wants to message you'), findsNothing);
    });

    testWidgets('a banner that could not be shown is kept, not lost', (
      t,
    ) async {
      // Taking the queue is what marks a request announced in the app, and the
      // show can still fail after the take: no Overlay to put it in. Dropping
      // it there is permanent, because the once-per-sender guard has already
      // counted it.
      final settings = AppSettingsService();
      await t.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<MeshCoreConnector>.value(value: connector),
            ChangeNotifierProvider(create: (_) => settings),
          ],
          child: Localizations(
            locale: const Locale('en'),
            delegates: AppLocalizations.localizationsDelegates.toList(),
            child: const Directionality(
              textDirection: TextDirection.ltr,
              // No Navigator and so no Overlay: TopToast has nowhere to go.
              child: IntroRequestBannerHost(child: SizedBox.shrink()),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();

      advertiseAndOptIn();
      connector.handleFrameForTest(inbound(0x7A, 'Mallory'));
      await t.pumpAndSettle();

      expect(find.text('Mallory wants to message you'), findsNothing);
      expect(
        connector.hasIntroRequestBanner,
        isTrue,
        reason: 'still owed to the user, so still queued',
      );
    });
  });

  group('the queue behind it', () {
    test('taking the banners empties the queue', () {
      advertiseAndOptIn();
      connector.handleFrameForTest(inbound(0x11, 'Alice'));
      expect(connector.hasIntroRequestBanner, isTrue);

      expect(connector.takeIntroRequestBanners().single.name, 'Alice');
      expect(connector.hasIntroRequestBanner, isFalse);
      expect(connector.takeIntroRequestBanners(), isEmpty);
    });

    test('a radio that does not advertise introductions queues nothing', () {
      connector.handleFrameForTest(inbound(0x11, 'Alice'));
      expect(connector.hasIntroRequestBanner, isFalse);
    });
  });
}
