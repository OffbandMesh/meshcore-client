import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/screens/map_screen.dart';
import 'package:meshcore_open/services/app_settings_service.dart';
import 'package:meshcore_open/services/map_tile_cache_service.dart';
import 'package:meshcore_open/services/path_history_service.dart';
import 'package:meshcore_open/services/storage_service.dart';
import 'package:meshcore_open/services/ui_view_state_service.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// #1334: disconnecting while on the Map tab left you on an empty map. The
/// other tabs return to the connect page; the map now does too.
void main() {
  late OffbandDatabase db;
  final navKey = GlobalKey<NavigatorState>();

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

  testWidgets('a disconnect on the map returns to the connect page', (t) async {
    final connector = _Connection();
    await t.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(value: connector),
          ChangeNotifierProvider(create: (_) => AppSettingsService()),
          ChangeNotifierProvider(
            create: (_) => PathHistoryService(StorageService()),
          ),
          Provider(create: (_) => MapTileCacheService()),
          ChangeNotifierProvider(create: (_) => UiViewStateService()),
        ],
        child: MaterialApp(
          navigatorKey: navKey,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: Text('CONNECT PAGE')),
        ),
      ),
    );
    navKey.currentState!.push(
      MaterialPageRoute(builder: (_) => const MapScreen()),
    );
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(MapScreen), findsOneWidget);

    connector.drop();
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 500));
    }

    expect(find.byType(MapScreen), findsNothing);
    expect(find.text('CONNECT PAGE'), findsOneWidget);
  });
}

class _Connection extends MeshCoreConnector {
  bool _connected = true;

  @override
  bool get isConnected => _connected;

  void drop() {
    _connected = false;
    notifyListeners();
  }
}
