import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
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
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Owner, 2026-12-11: *"I lose connection to my radio, I come back, but I have
/// to remember who all I had been DMing with when it might have been a few
/// people, so that I can re-open the chats, rather than having them stay in
/// DM? Bad design."*
///
/// The conversation list has to come from what is on disk. These tests go
/// through the store rather than seeding the connector's in-memory maps, which
/// is the hole the first round of screen tests left: they proved the list
/// renders what is already loaded, which is not the question.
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

  /// A contact as the radio's sync stream delivers it.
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

  /// A connector on this radio, as a fresh connect leaves one: stores scoped
  /// to the radio's key and the contact cache hydrated from disk, which is
  /// what the connect handshake does before any sync frame arrives.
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

  /// The radio's full contact sync, which is what a reconnect runs.
  void syncContact(MeshCoreConnector c, int keyByte, String name) {
    c.handleFrameForTest(
      Uint8List.fromList([respCodeContactsStart, ...u32(1)]),
    );
    c.handleFrameForTest(contactFrame(keyByte, name));
    c.handleFrameForTest(Uint8List.fromList([respCodeEndOfContacts]));
  }

  Future<void> openDms(WidgetTester t, MeshCoreConnector c) async {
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
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const DmsScreen(),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('clearing a conversation takes it out of the list', (t) async {
    // Has to be a thread the summary knows about, which means coming back to
    // it: a deletion that only touches the store and the loaded history would
    // leave the thread listed under the message the user just deleted.
    final first = await connect();
    syncContact(first, 0x44, 'Dave');
    await t.pumpAndSettle();
    await first.sendMessage(
      first.contacts.firstWhere((x) => x.name == 'Dave'),
      'bringing the spare antenna',
    );
    await t.pumpAndSettle();

    final second = await connect();
    syncContact(second, 0x44, 'Dave');
    final dave = second.contacts.firstWhere((x) => x.name == 'Dave');
    await openDms(t, second);
    expect(find.text('Dave'), findsOneWidget, reason: 'precondition');
    expect(
      second.conversationPreviewsForTest.containsKey(dave.publicKeyHex),
      isTrue,
      reason: 'precondition: the summary is what is holding this thread',
    );

    await second.clearMessagesForContact(dave);
    await t.pumpAndSettle();

    expect(find.text('Dave'), findsNothing);
    expect(find.textContaining('bringing the spare antenna'), findsNothing);
  });

  testWidgets('deleting the only message takes the thread with it', (t) async {
    final first = await connect();
    syncContact(first, 0x55, 'Erin');
    await t.pumpAndSettle();
    await first.sendMessage(
      first.contacts.firstWhere((x) => x.name == 'Erin'),
      'wrong window, sorry',
    );
    await t.pumpAndSettle();

    final second = await connect();
    syncContact(second, 0x55, 'Erin');
    final erin = second.contacts.firstWhere((x) => x.name == 'Erin');
    await openDms(t, second);
    expect(find.text('Erin'), findsOneWidget, reason: 'precondition');
    expect(
      second.conversationPreviewsForTest.containsKey(erin.publicKeyHex),
      isTrue,
      reason: 'precondition: the summary knows this thread',
    );

    await second.deleteMessage(second.getMessages(erin).single);
    await t.pumpAndSettle();

    expect(find.text('Erin'), findsNothing);
    expect(find.textContaining('wrong window, sorry'), findsNothing);
  });

  testWidgets('another radio never shows this radio\'s conversations', (
    t,
  ) async {
    // Per-radio isolation (#853): the summary is keyed by the radio, and a
    // second radio holding the same contact must read its own, not this one's.
    final mine = await connect();
    syncContact(mine, 0x66, 'Frank');
    await t.pumpAndSettle();
    final frank = mine.contacts.firstWhere((x) => x.name == 'Frank');
    await mine.sendMessage(frank, 'only this radio knows this');
    await t.pumpAndSettle();

    final other = MeshCoreConnector();
    addTearDown(other.dispose);
    other.sendFrameOverrideForTest = (_) {};
    other.setSelfPublicKeyForTest(
      Uint8List.fromList(List<int>.filled(32, 0xBB)),
    );
    other.wireMessageStoreForTest();
    other.setConnectedForTest();
    await other.loadContactCacheForTest(other.selfPublicKeyHex);
    syncContact(other, 0x66, 'Frank');
    await openDms(t, other);

    expect(
      find.textContaining('only this radio knows this'),
      findsNothing,
      reason: 'the other radio has no history with Frank',
    );
    expect(find.text('Frank'), findsNothing);
  });

  testWidgets('a conversation from an earlier session is in the list', (
    t,
  ) async {
    // Session one: a contact, and a message to them that lands on disk.
    final first = await connect();
    syncContact(first, 0x11, 'Alice');
    await t.pumpAndSettle();
    final alice = first.contacts.firstWhere((c) => c.name == 'Alice');
    await first.sendMessage(alice, 'see you at the ridge');
    await t.pumpAndSettle();
    expect(
      first.getMessages(alice),
      isNotEmpty,
      reason: 'precondition: the message exists in session one',
    );

    // Coming back: a new connector on the same radio and the same storage,
    // with the radio syncing its contacts as it does on every connect.
    final second = await connect();
    syncContact(second, 0x11, 'Alice');
    await openDms(t, second);

    expect(
      find.text('Alice'),
      findsOneWidget,
      reason: 'the conversation is on disk, so it belongs in the list',
    );
    expect(find.textContaining('see you at the ridge'), findsOneWidget);
  });

  testWidgets('a reconnect that syncs no contact still lists the thread', (
    t,
  ) async {
    // The reconnect case the owner hit. Contacts come back from the cache, but
    // the radio's sync is since-filtered, so a contact that has not changed
    // delivers no frame at all, and a frame is what used to trigger the
    // per-contact history load. Contacts was full and DMs was empty.
    final first = await connect();
    syncContact(first, 0x33, 'Carol');
    await t.pumpAndSettle();
    final carol = first.contacts.firstWhere((c) => c.name == 'Carol');
    await first.sendMessage(carol, 'at the saddle, no wind');
    await t.pumpAndSettle();

    final second = await connect();
    await t.pumpAndSettle();
    expect(
      second.contacts.map((c) => c.name),
      contains('Carol'),
      reason: 'precondition: the contact came back from the cache',
    );

    await openDms(t, second);

    expect(
      find.text('Carol'),
      findsOneWidget,
      reason: 'the conversation is on disk and the contact is known',
    );
    expect(find.textContaining('at the saddle, no wind'), findsOneWidget);
    expect(
      second.loadedConversationKeysForTest,
      isEmpty,
      reason: 'listed from the summary read, without loading any history',
    );
  });
}
