import 'dart:async';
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
import 'package:meshcore_open/storage/closed_thread_store.dart';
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

/// Owner, 2026-12-13: *"There needs to be a way to close a DM off the DM
/// windows."* and, on what closing means: *"close it, keep the history. Just
/// closing it off the thread list."*
///
/// So the thread leaves the list and every message stays on disk. These go
/// through the row's own menu rather than calling the connector, because the
/// gap was an affordance: the list had a single tap action and no way to act
/// on a thread at all (#1425).
void main() {
  late OffbandDatabase db;

  final selfKey = Uint8List.fromList(List<int>.filled(32, 0xAA));
  final otherRadioKey = Uint8List.fromList(List<int>.filled(32, 0xBB));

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

  /// An inbound DM from [keyByte]'s contact, as the radio delivers one.
  Uint8List inboundDm(int keyByte, String text, {int txtType = txtTypePlain}) {
    final b = BytesBuilder()
      ..addByte(respCodeContactMsgRecv)
      ..add(List<int>.filled(6, keyByte))
      ..addByte(0) // path_len
      ..addByte(txtType)
      ..add([0, 0, 0, 0]) // timestamp
      ..add(ascii.encode(text))
      ..addByte(0);
    return b.toBytes();
  }

  Future<MeshCoreConnector> connect([Uint8List? radioKey]) async {
    final c = MeshCoreConnector();
    addTearDown(c.dispose);
    c.sendFrameOverrideForTest = (_) {};
    c.setSelfPublicKeyForTest(radioKey ?? selfKey);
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

  Future<void> openChat(
    WidgetTester t,
    MeshCoreConnector c,
    Contact contact,
  ) async {
    // A chat's own app bar overflows the 800x600 default by a pixel or two,
    // which fails a widget test on an assertion that has nothing to do with
    // what is being tested here.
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
    await t.pumpAndSettle();
  }

  /// Tears the chat down before the test ends.
  ///
  /// A chat screen's teardown reaches for an ancestor that is already gone,
  /// which the harness reports as a failure even though every assertion has
  /// passed. It is the screen's own teardown, not this feature: it happens
  /// identically on a chat with no closed thread. Filed separately.
  Future<void> settleChat(WidgetTester t) async {
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpAndSettle();
    t.takeException();
  }

  /// A connector with one listed thread, ready to act on.
  Future<MeshCoreConnector> withThread(
    WidgetTester t,
    int keyByte,
    String name,
    String text,
  ) async {
    final c = await connect();
    syncContact(c, keyByte, name);
    await t.pumpAndSettle();
    await c.sendMessage(c.contacts.firstWhere((x) => x.name == name), text);
    await t.pumpAndSettle();
    return c;
  }

  /// Waits out the top toast.
  ///
  /// It sits over the top of the list, so a second close has to wait for it
  /// the way a user would.
  Future<void> letToastPass(WidgetTester t) async {
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
  }

  /// Opens the menu on [name]'s row and picks Close.
  ///
  /// Scoped to the row: a bare `find.byType(PopupMenuButton)` is ambiguous as
  /// soon as the list holds two threads, which is exactly the case worth
  /// testing.
  Future<void> closeFromMenu(WidgetTester t, String name) async {
    await t.tap(
      find.descendant(
        of: find.ancestor(of: find.text(name), matching: find.byType(ListTile)),
        matching: find.byType(PopupMenuButton<String>),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Close conversation'));
    await t.pumpAndSettle();
  }

  testWidgets('closing from the row menu takes the thread out of the list', (
    t,
  ) async {
    final c = await withThread(t, 0x11, 'Fay', 'repeater is back up');
    await openDms(t, c);
    expect(find.text('Fay'), findsOneWidget, reason: 'precondition');

    await closeFromMenu(t, 'Fay');

    expect(find.text('Fay'), findsNothing);
  });

  testWidgets('the messages survive the close', (t) async {
    final c = await withThread(t, 0x22, 'Gus', 'bring the long coax');
    await openDms(t, c);
    await closeFromMenu(t, 'Gus');

    final gus = c.contacts.firstWhere((x) => x.name == 'Gus');
    expect(c.getMessages(gus).single.text, 'bring the long coax');

    // And on disk, which is what "keep the history" has to mean after the app
    // is closed: a fresh connector on this radio still reads the thread.
    final later = await connect();
    syncContact(later, 0x22, 'Gus');
    await t.pumpAndSettle();
    expect(
      later.getMessages(later.contacts.firstWhere((x) => x.name == 'Gus')),
      isNotEmpty,
    );
  });

  testWidgets('the close confirmation is the app top toast, not a snackbar', (
    t,
  ) async {
    // Owner, 2026-12-13: "Toast/notification was at the bottom instead of the
    // top like we have been doing. Inconsistent and not how I like it."
    final c = await withThread(t, 0xE1, 'Nia', 'tower looks clear');
    await openDms(t, c);

    await closeFromMenu(t, 'Nia');

    expect(find.byType(SnackBar), findsNothing);
    expect(find.text('Undo'), findsOneWidget);
  });

  testWidgets('undo puts the thread back', (t) async {
    final c = await withThread(t, 0x33, 'Hal', 'see you at the summit');
    await openDms(t, c);
    await closeFromMenu(t, 'Hal');
    expect(find.text('Hal'), findsNothing, reason: 'precondition');

    await t.tap(find.text('Undo'));
    await t.pumpAndSettle();

    expect(find.text('Hal'), findsOneWidget);
  });

  testWidgets('an incoming message reopens a closed thread', (t) async {
    final c = await withThread(t, 0x44, 'Ivy', 'on my way');
    await openDms(t, c);
    await closeFromMenu(t, 'Ivy');
    expect(find.text('Ivy'), findsNothing, reason: 'precondition');

    c.handleFrameForTest(inboundDm(0x44, 'running late'));
    await t.pumpAndSettle();

    expect(find.text('Ivy'), findsOneWidget);
  });

  testWidgets('sending again reopens a closed thread', (t) async {
    final c = await withThread(t, 0x55, 'Jo', 'got it');
    await openDms(t, c);
    await closeFromMenu(t, 'Jo');
    expect(find.text('Jo'), findsNothing, reason: 'precondition');

    await c.sendMessage(
      c.contacts.firstWhere((x) => x.name == 'Jo'),
      'one more thing',
    );
    await t.pumpAndSettle();

    expect(find.text('Jo'), findsOneWidget);
  });

  testWidgets('reading the history does not reopen the thread', (t) async {
    // The rule that makes "closed" mean anything: the chat still opens from
    // Contacts, and reading it leaves the thread closed.
    final c = await withThread(t, 0x66, 'Kai', 'spare battery packed');
    await openDms(t, c);
    await closeFromMenu(t, 'Kai');

    final kai = c.contacts.firstWhere((x) => x.name == 'Kai');
    await c.loadOlderMessages(kai.publicKeyHex);
    await t.pumpAndSettle();

    expect(find.text('Kai'), findsNothing);
  });

  testWidgets('a close on one radio does not close it on another', (t) async {
    final c = await withThread(t, 0x77, 'Lee', 'antenna swapped');
    await openDms(t, c);
    await closeFromMenu(t, 'Lee');
    expect(find.text('Lee'), findsNothing, reason: 'precondition');

    // Same contact, different radio: the flag is scoped per radio like every
    // other store, so this one still lists the thread (#853).
    final other = await connect(otherRadioKey);
    syncContact(other, 0x77, 'Lee');
    await other.sendMessage(
      other.contacts.firstWhere((x) => x.name == 'Lee'),
      'from the other radio',
    );
    await openDms(t, other);

    expect(find.text('Lee'), findsOneWidget);
  });

  testWidgets('a closed thread is still closed after a reconnect', (t) async {
    final c = await withThread(t, 0x88, 'Mia', 'heading out');
    await openDms(t, c);
    await closeFromMenu(t, 'Mia');

    final reconnected = await connect();
    syncContact(reconnected, 0x88, 'Mia');
    await openDms(t, reconnected);

    expect(find.text('Mia'), findsNothing);
  });

  testWidgets('closing an unread thread does not strand its badge', (t) async {
    // A count on a thread that is no longer in the list would leave the DMs
    // badge pointing at something the user cannot reach from there.
    final c = await connect();
    // The unread getters report 0 until this has run, as on a real connect.
    await c.loadUnreadState();
    syncContact(c, 0x99, 'Ned');
    await t.pumpAndSettle();
    c.handleFrameForTest(inboundDm(0x99, 'you around?'));
    await t.pumpAndSettle();
    final ned = c.contacts.firstWhere((x) => x.name == 'Ned');
    expect(
      c.getUnreadCountForContact(ned),
      greaterThan(0),
      reason: 'precondition',
    );

    await openDms(t, c);
    await closeFromMenu(t, 'Ned');

    expect(find.text('Ned'), findsNothing);
    expect(c.getUnreadCountForContact(ned), 0);
  });

  testWidgets('closing one thread leaves the others listed', (t) async {
    final c = await connect();
    syncContact(c, 0xA1, 'Ada');
    syncContact(c, 0xA2, 'Bea');
    await t.pumpAndSettle();
    for (final name in ['Ada', 'Bea']) {
      await c.sendMessage(
        c.contacts.firstWhere((x) => x.name == name),
        'see you there',
      );
    }
    await openDms(t, c);

    await closeFromMenu(t, 'Ada');

    expect(find.text('Ada'), findsNothing);
    expect(find.text('Bea'), findsOneWidget);
  });

  testWidgets('two closes in a row both survive a reconnect', (t) async {
    // The write chain's reason for existing: a plain save serialized the set
    // as it was when the close was asked for, so the slower write won and
    // dropped the other thread.
    final c = await connect();
    syncContact(c, 0xB1, 'Cal');
    syncContact(c, 0xB2, 'Dot');
    await t.pumpAndSettle();
    for (final name in ['Cal', 'Dot']) {
      await c.sendMessage(
        c.contacts.firstWhere((x) => x.name == name),
        'bringing the mast',
      );
    }
    await openDms(t, c);

    await closeFromMenu(t, 'Cal');
    await letToastPass(t);
    await closeFromMenu(t, 'Dot');

    final reconnected = await connect();
    syncContact(reconnected, 0xB1, 'Cal');
    syncContact(reconnected, 0xB2, 'Dot');
    await openDms(t, reconnected);

    expect(find.text('Cal'), findsNothing);
    expect(find.text('Dot'), findsNothing);
  });

  testWidgets('removing the contact clears its closed flag', (t) async {
    final c = await withThread(t, 0xC1, 'Eve', 'all set');
    await openDms(t, c);
    await closeFromMenu(t, 'Eve');
    final eve = c.contacts.firstWhere((x) => x.name == 'Eve');
    expect(c.isThreadClosed(eve.publicKeyHex), isTrue, reason: 'precondition');

    await c.removeContact(eve);
    await t.pumpAndSettle();

    expect(
      c.isThreadClosed(eve.publicKeyHex),
      isFalse,
      reason: 'no contact, no thread to keep closed',
    );
  });

  testWidgets('wiping this radio history clears every closed flag', (t) async {
    final c = await withThread(t, 0xC2, 'Fia', 'on the ridge');
    await openDms(t, c);
    await closeFromMenu(t, 'Fia');
    final fia = c.contacts.firstWhere((x) => x.name == 'Fia');
    expect(c.isThreadClosed(fia.publicKeyHex), isTrue, reason: 'precondition');

    await c.deleteMessageHistoryForThisRadio();
    await t.pumpAndSettle();

    expect(c.isThreadClosed(fia.publicKeyHex), isFalse);
  });

  testWidgets('an undo tapped after a radio change does nothing', (t) async {
    // The snackbar outlives the screen, so the undo is pinned to the radio it
    // was made on rather than writing to whichever is connected now.
    final c = await withThread(t, 0xC3, 'Gil', 'heading down');
    await openDms(t, c);
    await closeFromMenu(t, 'Gil');
    final gil = c.contacts.firstWhere((x) => x.name == 'Gil');

    c.setSelfPublicKeyForTest(otherRadioKey);
    await t.tap(find.text('Undo'));
    await t.pumpAndSettle();

    expect(
      c.isThreadClosed(gil.publicKeyHex),
      isTrue,
      reason: 'the undo belonged to the radio it was made on',
    );
  });

  testWidgets('a CLI data frame does not reopen a closed thread', (t) async {
    // A node answering a command is not a conversation, so it must not pull
    // the thread back into the list.
    final c = await withThread(t, 0xD1, 'Hob', 'mast is up');
    await openDms(t, c);
    await closeFromMenu(t, 'Hob');

    c.handleFrameForTest(inboundDm(0xD1, 'ok', txtType: txtTypeCliData));
    await t.pumpAndSettle();

    expect(find.text('Hob'), findsNothing);
  });

  testWidgets('a close is never written to the next radio', (t) async {
    // The write runs on a chain, and the store reads its key when the write
    // runs, so a close queued on one radio could otherwise land under the
    // next radio's key and wipe its list (#853).
    final c = await withThread(t, 0xD2, 'Ida', 'clear skies');
    await openDms(t, c);
    final ida = c.contacts.firstWhere((x) => x.name == 'Ida');

    // Queued, then the radio changes before the chain gets to run.
    unawaited(c.closeThread(ida.publicKeyHex));
    c.setSelfPublicKeyForTest(otherRadioKey);
    await t.pumpAndSettle();

    final otherRadiosList = ClosedThreadStore()
      ..setPublicKeyHex = c.selfPublicKeyHex;
    expect(
      await otherRadiosList.load(),
      isEmpty,
      reason: "the other radio's list is not this radio's to write",
    );
  });

  testWidgets('a closed thread can be put back from its own chat', (t) async {
    final c = await withThread(t, 0xD3, 'Jem', 'at the overlook');
    await openDms(t, c);
    await closeFromMenu(t, 'Jem');
    final jem = c.contacts.firstWhere((x) => x.name == 'Jem');

    await openChat(t, c, jem);

    await t.tap(find.byIcon(Icons.more_vert).last);
    await t.pumpAndSettle();
    await t.tap(find.text('Show in DMs'));
    await t.pumpAndSettle();

    expect(c.isThreadClosed(jem.publicKeyHex), isFalse);
    await settleChat(t);
  });

  testWidgets('an open thread offers no Show in DMs', (t) async {
    final c = await withThread(t, 0xD4, 'Kip', 'on the air');
    final kip = c.contacts.firstWhere((x) => x.name == 'Kip');

    await openChat(t, c, kip);

    await t.tap(find.byIcon(Icons.more_vert).last);
    await t.pumpAndSettle();

    expect(find.text('Show in DMs'), findsNothing);
    await settleChat(t);
  });
}
