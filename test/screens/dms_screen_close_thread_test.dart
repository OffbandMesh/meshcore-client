import 'dart:convert';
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

  /// Opens the row's menu and picks Close.
  Future<void> closeFromMenu(WidgetTester t) async {
    await t.tap(find.byType(PopupMenuButton<String>));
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

    await closeFromMenu(t);

    expect(find.text('Fay'), findsNothing);
  });

  testWidgets('the messages survive the close', (t) async {
    final c = await withThread(t, 0x22, 'Gus', 'bring the long coax');
    await openDms(t, c);
    await closeFromMenu(t);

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

  testWidgets('undo puts the thread back', (t) async {
    final c = await withThread(t, 0x33, 'Hal', 'see you at the summit');
    await openDms(t, c);
    await closeFromMenu(t);
    expect(find.text('Hal'), findsNothing, reason: 'precondition');

    await t.tap(find.text('Undo'));
    await t.pumpAndSettle();

    expect(find.text('Hal'), findsOneWidget);
  });

  testWidgets('an incoming message reopens a closed thread', (t) async {
    final c = await withThread(t, 0x44, 'Ivy', 'on my way');
    await openDms(t, c);
    await closeFromMenu(t);
    expect(find.text('Ivy'), findsNothing, reason: 'precondition');

    c.handleFrameForTest(inboundDm(0x44, 'running late'));
    await t.pumpAndSettle();

    expect(find.text('Ivy'), findsOneWidget);
  });

  testWidgets('sending again reopens a closed thread', (t) async {
    final c = await withThread(t, 0x55, 'Jo', 'got it');
    await openDms(t, c);
    await closeFromMenu(t);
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
    await closeFromMenu(t);

    final kai = c.contacts.firstWhere((x) => x.name == 'Kai');
    await c.loadOlderMessages(kai.publicKeyHex);
    await t.pumpAndSettle();

    expect(find.text('Kai'), findsNothing);
  });

  testWidgets('a close on one radio does not close it on another', (t) async {
    final c = await withThread(t, 0x77, 'Lee', 'antenna swapped');
    await openDms(t, c);
    await closeFromMenu(t);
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
    await closeFromMenu(t);

    final reconnected = await connect();
    syncContact(reconnected, 0x88, 'Mia');
    await openDms(t, reconnected);

    expect(find.text('Mia'), findsNothing);
  });
}
