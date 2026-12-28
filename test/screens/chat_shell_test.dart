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
import 'package:meshcore_open/screens/dms_screen.dart';
import 'package:meshcore_open/screens/contacts_screen.dart';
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
import 'package:meshcore_open/widgets/app_destination.dart';
import 'package:meshcore_open/widgets/mention_autocomplete.dart';
import 'package:meshcore_open/widgets/app_shell.dart';
import 'package:meshcore_open/widgets/dm_drawer_list.dart';
import 'package:meshcore_open/widgets/quick_switch_bar.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Owner, 2026-12-22, looking at a DM on Windows: *"When you're in a DM,
/// there's no way to see what else is going on."*
///
/// A channel chat carries the shell, with the bar and the panel, for the
/// reason written at its own call site: on desktop there is no system back
/// button. The DM chat was the one chat surface that never got it (#1464).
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
      ..addByte(0)
      ..addByte(0xFF)
      ..add(List<int>.filled(64, 0))
      ..add(Uint8List(32)..setRange(0, name.length, name.codeUnits))
      ..add(u32(1790000000))
      ..add(u32(0))
      ..add(u32(0))
      ..add(u32(1790000000));
    return b.toBytes();
  }

  Uint8List inboundDm(int keyByte, String text) {
    final b = BytesBuilder()
      ..addByte(respCodeContactMsgRecv)
      ..add(List<int>.filled(6, keyByte))
      ..addByte(0)
      ..addByte(txtTypePlain)
      ..add(u32(1790000000))
      ..add(ascii.encode(text))
      ..addByte(0);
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

  void syncContacts(MeshCoreConnector c, Map<int, String> contacts) {
    c.handleFrameForTest(
      Uint8List.fromList([respCodeContactsStart, ...u32(contacts.length)]),
    );
    contacts.forEach((keyByte, name) {
      c.handleFrameForTest(contactFrame(keyByte, name));
    });
    c.handleFrameForTest(Uint8List.fromList([respCodeEndOfContacts]));
  }

  /// A mounted chat never reaches a settled frame, so pumpAndSettle spends
  /// the whole timeout rather than failing (#1427).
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
    // A chat's app bar overflows the 800x600 default by a pixel or two, on an
    // assertion unrelated to this (#1427). Wide enough to pin the panel, so
    // the conversation list is laid out beside the chat.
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

  /// Two conversations, so the panel has somewhere to go.
  Future<MeshCoreConnector> withTwoThreads(WidgetTester t) async {
    final c = await connect();
    syncContacts(c, {0x41: 'Soren', 0x42: 'Pell'});
    await t.pump();
    c.handleFrameForTest(inboundDm(0x41, 'at the gate'));
    await t.pump();
    c.handleFrameForTest(inboundDm(0x42, 'on my way'));
    await t.pump();
    return c;
  }

  /// The panel is docked only when the user has pinned it, so a test opens
  /// it the way a user does.
  Future<void> openPanel(WidgetTester t) async {
    await t.tap(find.byIcon(Icons.menu));
    await pumpChat(t);
  }

  testWidgets('a DM chat carries the bottom bar', (t) async {
    final c = await withTwoThreads(t);
    final soren = c.contacts.firstWhere((x) => x.name == 'Soren');

    await openChat(t, c, soren);

    expect(find.byType(QuickSwitchBar), findsOneWidget);
  });

  testWidgets('its tab is DMs, and it is a pushed detail', (t) async {
    final c = await withTwoThreads(t);
    final soren = c.contacts.firstWhere((x) => x.name == 'Soren');

    await openChat(t, c, soren);

    final shell = t.widget<AppShell>(find.byType(AppShell));
    expect(shell.selected, AppDestination.dms);
    expect(
      shell.isTopLevel,
      isFalse,
      reason: 'Back pops to the conversation list, not to the background',
    );
  });

  testWidgets('the panel lists the other conversations', (t) async {
    final c = await withTwoThreads(t);
    final soren = c.contacts.firstWhere((x) => x.name == 'Soren');

    await openChat(t, c, soren);
    await openPanel(t);

    expect(find.byType(DmDrawerList), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(DmDrawerList),
        matching: find.text('Pell'),
      ),
      findsOneWidget,
      reason: 'the other conversation is reachable without backing out',
    );
  });

  testWidgets('choosing one from the panel swaps the conversation', (t) async {
    final c = await withTwoThreads(t);
    final soren = c.contacts.firstWhere((x) => x.name == 'Soren');

    await openChat(t, c, soren);
    await openPanel(t);
    await t.tap(
      find.descendant(
        of: find.byType(DmDrawerList),
        matching: find.text('Pell'),
      ),
    );
    await pumpChat(t);

    final chat = t.widget<ChatScreen>(find.byType(ChatScreen));
    expect(chat.contact.name, 'Pell');
    expect(
      find.byType(ChatScreen),
      findsOneWidget,
      reason: 'replaced, not stacked on top of the first chat',
    );
  });

  testWidgets('a tab leaves the chat rather than stacking on it', (t) async {
    // _handleQuickSwitch pops before it switches, so the chat does not sit
    // under the destination. With the chat as the only route there is
    // nothing to pop, which used to take the app down with it.
    final c = await withTwoThreads(t);
    final soren = c.contacts.firstWhere((x) => x.name == 'Soren');

    await openChat(t, c, soren);
    await t.tap(find.text('Contacts'));
    await pumpChat(t);

    expect(find.byType(ChatScreen), findsNothing);
    expect(find.byType(ContactsScreen), findsOneWidget);
  });

  testWidgets('the DMs tab from a chat opened as the only route still lands', (
    t,
  ) async {
    final c = await withTwoThreads(t);
    final soren = c.contacts.firstWhere((x) => x.name == 'Soren');

    await openChat(t, c, soren);
    await t.tap(find.text('DMs'));
    await pumpChat(t);

    expect(find.byType(DmsScreen), findsOneWidget);
    expect(find.byType(ChatScreen), findsNothing);
  });

  testWidgets('a half-typed message survives switching conversation', (
    t,
  ) async {
    final c = await withTwoThreads(t);
    final soren = c.contacts.firstWhere((x) => x.name == 'Soren');

    await openChat(t, c, soren);
    expect(
      find.byType(MentionAutocompleteField),
      findsOneWidget,
      reason: 'the composer is the field being typed into',
    );
    await t.enterText(
      find.descendant(
        of: find.byType(MentionAutocompleteField),
        matching: find.byType(EditableText),
      ),
      'brb',
    );
    await pumpChat(t);
    expect(
      t
          .widget<EditableText>(
            find.descendant(
              of: find.byType(MentionAutocompleteField),
              matching: find.byType(EditableText),
            ),
          )
          .controller
          .text,
      'brb',
      // Short on purpose: with no negotiated MTU the harness's composer
      // budget is a few bytes (#592), and a longer sample is truncated as it
      // is typed, which has nothing to do with what this test is about.
      reason: 'typed into the composer',
    );

    await openPanel(t);
    await t.tap(
      find.descendant(
        of: find.byType(DmDrawerList),
        matching: find.text('Pell'),
      ),
    );
    await pumpChat(t);
    await openPanel(t);
    await t.tap(
      find.descendant(
        of: find.byType(DmDrawerList),
        matching: find.text('Soren'),
      ),
    );
    await pumpChat(t);

    final composer = t.widget<EditableText>(
      find.descendant(
        of: find.byType(MentionAutocompleteField),
        matching: find.byType(EditableText),
      ),
    );
    expect(composer.controller.text, 'brb');
  });
}
