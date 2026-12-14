import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/models/contact.dart';
import 'package:meshcore_open/screens/chat_screen.dart';
import 'package:meshcore_open/services/app_settings_service.dart';
import 'package:meshcore_open/services/block_service.dart';
import 'package:meshcore_open/services/chat_text_scale_service.dart';
import 'package:meshcore_open/services/path_history_service.dart';
import 'package:meshcore_open/services/region_scope_banner_service.dart';
import 'package:meshcore_open/services/storage_service.dart';
import 'package:meshcore_open/services/translation_service.dart';
import 'package:meshcore_open/services/ui_view_state_service.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Owner, 2026-12-13: *"if I open a chat with someone in my list before sync
/// finishes, the historical messages don't show even though we're storing them
/// in our database. It waits until sync finishes to show them."*
///
/// A conversation is only read from the store when that contact's sync frame
/// arrives, so a chat opened before the frame renders empty and the user sees
/// their history missing. The contacts are already there, restored from the
/// per-radio cache on connect, which is what makes the chat reachable at all
/// (#1431, the chat-side half of #1414).
void main() {
  late OffbandDatabase db;

  final selfKey = Uint8List.fromList(List<int>.filled(32, 0xAA));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    db = OffbandDatabase(NativeDatabase.memory());
    BlobStore.overrideForTest(BlobStore(db));
  });

  tearDown(() async {
    BlobStore.clearTestOverride();
    await db.close();
  });

  Uint8List u32(int v) =>
      Uint8List(4)..buffer.asByteData().setUint32(0, v, Endian.little);

  Uint8List contactFrame(int keyByte, String name) {
    final b = BytesBuilder()
      ..addByte(respCodeContact)
      ..add(List<int>.filled(32, keyByte))
      ..addByte(advTypeChat)
      ..addByte(0) // flags
      ..addByte(0xFF) // flood path
      ..add(List<int>.filled(64, 0))
      ..add(Uint8List(32)..setRange(0, name.length, name.codeUnits))
      ..add(u32(1790000000))
      ..add(u32(0))
      ..add(u32(0))
      ..add(u32(1790000000));
    return b.toBytes();
  }

  Future<MeshCoreConnector> connect() async {
    final c = MeshCoreConnector();
    addTearDown(c.dispose);
    c.sendFrameOverrideForTest = (_) {};
    c.setSelfPublicKeyForTest(selfKey);
    c.wireMessageStoreForTest();
    c.setConnectedForTest();
    await c.loadContactCacheForTest(c.selfPublicKeyHex);
    return c;
  }

  void syncContact(MeshCoreConnector c, int keyByte, String name) {
    c.handleFrameForTest(
      Uint8List.fromList([respCodeContactsStart, ...u32(1)]),
    );
    c.handleFrameForTest(contactFrame(keyByte, name));
    c.handleFrameForTest(Uint8List.fromList([respCodeEndOfContacts]));
  }

  /// Pumps a few frames instead of settling.
  ///
  /// Something in a mounted chat never reaches a settled frame, so
  /// pumpAndSettle here spends the whole test timeout rather than failing
  /// (#1427). Fixed frames are enough: the load is a resolved future away.
  Future<void> pumpChat(WidgetTester t) async {
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> openChat(
    WidgetTester t,
    MeshCoreConnector c,
    Contact contact,
  ) async {
    // A chat's app bar overflows the 800x600 default by a pixel or two, which
    // fails a widget test on an assertion unrelated to this (#1427).
    await t.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final settings = AppSettingsService();
    await t.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(value: c),
          ChangeNotifierProvider(create: (_) => settings),
          ChangeNotifierProvider(create: (_) => BlockService()),
          ChangeNotifierProvider(create: (_) => ChatTextScaleService()),
          ChangeNotifierProvider(create: (_) => TranslationService(settings)),
          ChangeNotifierProvider(create: (_) => UiViewStateService()),
          ChangeNotifierProvider(create: (_) => RegionScopeBannerService()),
          ChangeNotifierProvider(
            create: (_) => PathHistoryService(StorageService()),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ChatScreen(contact: contact),
        ),
      ),
    );
    await pumpChat(t);
  }

  /// Tears the chat down before the test ends: its teardown reaches for an
  /// ancestor that is already gone, which the harness reports as a failure
  /// even when every assertion passed (#1427).
  Future<void> settleChat(WidgetTester t) async {
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(milliseconds: 50));
    t.takeException();
  }

  Uint8List inboundDm(int keyByte, String text) {
    final b = BytesBuilder()
      ..addByte(respCodeContactMsgRecv)
      ..add(List<int>.filled(6, keyByte))
      ..addByte(0) // path_len
      ..addByte(txtTypePlain)
      ..add([0, 0, 0, 0]) // timestamp
      ..add(ascii.encode(text))
      ..addByte(0);
    return b.toBytes();
  }

  /// History on disk for this radio, written by an earlier session.
  Future<void> seedHistory(
    WidgetTester t,
    int keyByte,
    String name,
    String text,
  ) async {
    final first = await connect();
    syncContact(first, keyByte, name);
    await t.pump();
    first.handleFrameForTest(inboundDm(keyByte, text));
    await t.pump();
  }

  testWidgets('a chat opened before any sync frame shows its history', (
    t,
  ) async {
    await seedHistory(t, 0x31, 'Ora', 'the repeater is on the tower');

    // A fresh connect: contacts come back from the per-radio cache, and no
    // sync frame has arrived yet. This is the window the owner hit.
    final c = await connect();
    final ora = c.contacts.firstWhere((x) => x.name == 'Ora');
    expect(
      c.getMessages(ora),
      isEmpty,
      reason: 'precondition: nothing is loaded in memory yet',
    );

    await openChat(t, c, ora);

    expect(find.textContaining('the repeater is on the tower'), findsOneWidget);
    await settleChat(t);
  });

  testWidgets('a sync frame after the chat opened does not duplicate it', (
    t,
  ) async {
    await seedHistory(t, 0x32, 'Pax', 'bringing the spare battery');

    final c = await connect();
    final pax = c.contacts.firstWhere((x) => x.name == 'Pax');
    await openChat(t, c, pax);
    expect(
      find.textContaining('bringing the spare battery'),
      findsOneWidget,
      reason: 'precondition',
    );

    // The sync catches up while the chat is open.
    syncContact(c, 0x32, 'Pax');
    await pumpChat(t);

    expect(find.textContaining('bringing the spare battery'), findsOneWidget);
    expect(c.getMessages(pax).length, 1);
    await settleChat(t);
  });

  testWidgets('opening a chat whose history is already loaded is a no-op', (
    t,
  ) async {
    await seedHistory(t, 0x33, 'Quin', 'see you on the ridge');

    final c = await connect();
    syncContact(c, 0x33, 'Quin');
    await t.pump();
    final quin = c.contacts.firstWhere((x) => x.name == 'Quin');
    expect(c.getMessages(quin).length, 1, reason: 'precondition');

    await openChat(t, c, quin);

    expect(c.getMessages(quin).length, 1);
    expect(find.textContaining('see you on the ridge'), findsOneWidget);
    await settleChat(t);
  });
}
