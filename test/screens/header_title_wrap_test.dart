import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/models/channel.dart';
import 'package:meshcore_open/screens/channel_chat_screen.dart';
import 'package:meshcore_open/services/app_settings_service.dart';
import 'package:meshcore_open/services/block_service.dart';
import 'package:meshcore_open/services/chat_text_scale_service.dart';
import 'package:meshcore_open/services/region_scope_banner_service.dart';
import 'package:meshcore_open/services/translation_service.dart';
import 'package:meshcore_open/services/ui_view_state_service.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// #1364, on a real screen: a long channel name was cut off in the header
/// ("#ohio-mesh-e..."). It must show whole, inside the header, at the
/// S26 Ultra's width and at a larger text size.
void main() {
  late OffbandDatabase db;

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

  for (final scaler in [TextScaler.noScaling, const TextScaler.linear(1.3)]) {
    testWidgets('a long channel name shows whole in the header ($scaler)', (
      t,
    ) async {
      t.view.physicalSize = const Size(411, 900);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      const name = '#ohio-mesh-emergency-net';
      final settings = AppSettingsService();
      await t.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<MeshCoreConnector>(
              create: (_) => MeshCoreConnector(),
            ),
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
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: scaler),
              child: child!,
            ),
            home: ChannelChatScreen(
              channel: Channel(index: 1, name: name, psk: Uint8List(16)),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();

      final bar = t.getRect(find.byType(AppBar).first);
      final title = t.renderObject<RenderParagraph>(find.text(name).first);
      expect(title.didExceedMaxLines, isFalse, reason: 'name cut off');
      final rect = t.getRect(find.text(name).first);
      expect(rect.top, greaterThanOrEqualTo(bar.top));
      expect(rect.bottom, lessThanOrEqualTo(bar.bottom));
      expect(t.takeException(), isNull);
    });
  }
}
