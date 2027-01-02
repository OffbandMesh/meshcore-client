import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/connector/offband_capability_advert.dart';
import 'package:meshcore_open/connector/offband_device_ui.dart';
import 'package:meshcore_open/connector/offband_dm_intro.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/models/contact.dart';
import 'package:meshcore_open/models/message.dart';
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
import 'package:meshcore_open/widgets/app_destination.dart';
import 'package:meshcore_open/widgets/quick_switch_bar.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The DMs destination and its conversation list (#1405, #1406, #1407).
///
/// The workflow this replaces: the only route into a DM was tapping a node in
/// Contacts, and a held introduction showed up as one more node in Discovered
/// Contacts with nothing saying a message was behind it.
void main() {
  late OffbandDatabase db;
  late MeshCoreConnector connector;

  /// Every frame the connector tried to send. Installed for all tests, not
  /// only the ones that assert on it: the opt-in handshake sends, and with no
  /// transport behind it that throws and the handshake never completes, so a
  /// `0x23` frame is then correctly ignored and the request rows never appear.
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

  Contact contact(int fill, String name, {int type = advTypeChat}) => Contact(
    publicKey: Uint8List.fromList(List<int>.filled(32, fill)),
    receivedName: name,
    type: type,
    pathLength: 0,
    path: Uint8List(0),
    lastSeen: DateTime.now(),
  );

  Message message(String text, DateTime at, {bool outgoing = false}) => Message(
    senderKey: Uint8List.fromList(List<int>.filled(32, 0xCC)),
    text: text,
    timestamp: at,
    isOutgoing: outgoing,
    messageId: '$text-${at.microsecondsSinceEpoch}',
    status: MessageStatus.delivered,
  );

  Future<void> openDms(WidgetTester t) async {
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
          home: const DmsScreen(),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  /// A real `0x23 INTRO_INBOUND` frame, so the test drives the parse path the
  /// radio drives rather than poking at the connector's state.
  List<int> inbound(int fill, String name, {int held = 1}) => [
    respCodeOffbandDeviceUi,
    offbandUiIntroInbound,
    ...List<int>.filled(32, fill),
    held,
    name.length,
    ...name.codeUnits,
  ];

  /// A radio advertising introductions, its settings read, and the opt-in
  /// echoed back with signal on. Inbound sweeps are gated on all three, so
  /// without this a `0x23` frame is correctly ignored.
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

  /// Opt in, then let one sender arrive. Safe to call more than once: the
  /// connector sends the opt-in a single time per connection.
  void arrive(int fill, String name, {int held = 1}) {
    advertiseAndOptIn();
    connector.handleFrameForTest(inbound(fill, name, held: held));
  }

  group('the destination itself', () {
    testWidgets('DMs is first and the unread dot is on it, not Contacts', (
      t,
    ) async {
      // The owner's call, 2026-12-07: Contacts goes back to being the node
      // directory, so a dot on both would light two tabs for one message.
      await openDms(t);

      final bar = t.widget<QuickSwitchBar>(find.byType(QuickSwitchBar));
      expect(bar.selected, AppDestination.dms);
      expect(
        AppDestination.values.first,
        AppDestination.dms,
        reason: 'DMs is the first destination',
      );

      final destinations = find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byType(NavigationDestination),
      );
      expect(t.widgetList(destinations).length, 4);
    });

    testWidgets('a waiting request lights the dot (#1410)', (t) async {
      // Comparing the bar against getTotalContactsUnreadCount() would pass on
      // an empty radio with both at zero while the badge was blind to
      // requests, which is the defect itself: a held introduction is neither
      // a contact nor a message, so no unread map holds it.
      arrive(0x7A, 'Mallory');
      await openDms(t);

      final bar = t.widget<QuickSwitchBar>(find.byType(QuickSwitchBar));
      expect(bar.dmsUnreadCount, 1);
      expect(
        connector.getTotalContactsUnreadCount(),
        0,
        reason: 'no unread message exists; the count comes from the request',
      );
    });

    testWidgets('Disconnect asks before it disconnects', (t) async {
      // A quick switch replaces the route, so DMs is the first route: popping
      // to the first route would pop nothing and never disconnect the radio.
      await openDms(t);
      await t.tap(find.byTooltip('Open navigation menu'));
      await t.pumpAndSettle();

      await t.tap(find.byTooltip('Disconnect'));
      await t.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(
        connector.state,
        MeshCoreConnectionState.connected,
        reason: 'still connected until the dialog is confirmed',
      );
    });
  });

  group('the conversation list', () {
    testWidgets('an empty radio says so rather than showing a blank list', (
      t,
    ) async {
      await openDms(t);
      expect(find.textContaining('No direct messages yet'), findsOneWidget);
    });

    testWidgets('lists only chat contacts that have history, newest first', (
      t,
    ) async {
      // A repeater that once answered a CLI command must not appear here, and
      // neither must a contact with no messages: this is a conversation list,
      // not the node list that Contacts already is.
      final alice = contact(0x11, 'Alice');
      final bob = contact(0x22, 'Bob');
      final silent = contact(0x33, 'Never Messaged');
      final repeater = contact(0x44, 'Repeater One', type: advTypeRepeater);
      connector.contactsForTest.addAll([alice, bob, silent, repeater]);

      final now = DateTime.now();
      connector.conversationsForTest[pubKeyToHex(alice.publicKey)] = [
        message('older', now.subtract(const Duration(minutes: 10))),
      ];
      connector.conversationsForTest[pubKeyToHex(bob.publicKey)] = [
        message('newer', now),
      ];
      connector.conversationsForTest[pubKeyToHex(repeater.publicKey)] = [
        message('cli reply', now),
      ];

      await openDms(t);

      expect(find.text('Alice'), findsOneWidget);
      expect(find.text('Bob'), findsOneWidget);
      expect(find.text('Never Messaged'), findsNothing);
      expect(find.text('Repeater One'), findsNothing);

      final tiles = t.widgetList<ListTile>(find.byType(ListTile)).toList();
      expect(
        (tiles.first.title as Text).data,
        'Bob',
        reason: 'newest conversation first',
      );
    });

    testWidgets('an emoji name keeps its whole first character', (t) async {
      // Slicing the first code unit of a surrogate pair rendered the avatar as
      // a replacement glyph. Mesh names use emoji.
      final rocket = contact(0x11, '🚀 Launch');
      connector.contactsForTest.add(rocket);
      connector.conversationsForTest[pubKeyToHex(rocket.publicKey)] = [
        message('lifting off', DateTime.now()),
      ];

      await openDms(t);
      expect(find.text('🚀L'), findsOneWidget);
    });

    testWidgets('the preview marks the user own last message', (t) async {
      final alice = contact(0x11, 'Alice');
      connector.contactsForTest.add(alice);
      connector.conversationsForTest[pubKeyToHex(alice.publicKey)] = [
        message('see you then', DateTime.now(), outgoing: true),
      ];

      await openDms(t);
      expect(find.text('You: see you then'), findsOneWidget);
    });
  });

  group('a pending request', () {
    testWidgets('shows the sender name, the key, and both choices', (t) async {
      // The name is signed by the key but NOT verified as truthful, so the key
      // is on screen beside it: accepting adds a stranger and releases their
      // message (#645, #751).
      arrive(0x7A, 'Mallory');
      await openDms(t);

      expect(find.textContaining('Mallory'), findsOneWidget);
      expect(find.textContaining('7a7a7a7a7a7a'), findsOneWidget);
      expect(find.text('Accept'), findsOneWidget);
      expect(find.text('Decline'), findsOneWidget);
    });

    testWidgets('requests sit above the conversations', (t) async {
      final alice = contact(0x11, 'Alice');
      connector.contactsForTest.add(alice);
      connector.conversationsForTest[pubKeyToHex(alice.publicKey)] = [
        message('hi', DateTime.now()),
      ];
      arrive(0x7A, 'Mallory');

      await openDms(t);

      final requestY = t.getTopLeft(find.textContaining('Mallory')).dy;
      final conversationY = t.getTopLeft(find.text('Alice')).dy;
      expect(
        requestY,
        lessThan(conversationY),
        reason: 'a waiting request is the thing needing a decision',
      );
    });

    testWidgets('how many messages are waiting is on the row', (t) async {
      arrive(0x7A, 'Mallory', held: 3);
      await openDms(t);
      expect(find.textContaining('3 messages waiting'), findsOneWidget);
    });

    testWidgets('a sender name cannot push the choices off the row', (t) async {
      // The sender picks its own name, so it is hostile input. Unbounded, 31
      // bytes of newlines grew the card until Accept and Decline sat below
      // the fold and the request could not be answered at all.
      arrive(0x7A, 'a\nb\nc\nd\ne\nf\ng\nh\ni\nj\nk\nl\nm\nn\no');
      await openDms(t);

      final title = t.widget<Text>(find.textContaining('wants to message'));
      expect(title.maxLines, 2);
      expect(title.overflow, TextOverflow.ellipsis);

      // And the buttons are still where a tap can reach them.
      expect(t.getRect(find.text('Accept')).bottom, lessThan(600));
      await t.tap(find.text('Decline'));
      await t.pumpAndSettle();
    });

    testWidgets('Decline sends 0x22 for that sender key', (t) async {
      arrive(0x7A, 'Mallory');
      await openDms(t);
      sent.clear(); // only what the tap sends, not the opt-in handshake

      await t.tap(find.text('Decline'));
      await t.pumpAndSettle();

      final decline = sent.where(
        (f) => f.length > 1 && f[1] == offbandUiIntroDecline,
      );
      expect(decline, hasLength(1), reason: 'one decline, for one sender');
      expect(
        decline.single.sublist(2, 34),
        List<int>.filled(32, 0x7A),
        reason: 'the key of the sender whose row was tapped',
      );
    });

    testWidgets('Accept adds the sender as a contact', (t) async {
      // Accepting IS the add: the radio releases the held message once the
      // sender becomes a contact. There is no separate accept command
      // (firmware #2327 section 3b).
      arrive(0x7A, 'Mallory');
      await openDms(t);
      sent.clear();

      await t.tap(find.text('Accept'));
      await t.pump();

      expect(
        sent.any((f) => f.isNotEmpty && f[0] == cmdAddUpdateContact),
        isTrue,
        reason: 'the add goes to the radio',
      );

      // The add then waits on the radio to confirm it (#1028: a contact is
      // added when the radio says so, never optimistically). Nothing answers
      // here, so let that wait time out rather than leaving its timer pending
      // past the end of the test.
      await t.pump(const Duration(seconds: 6));
      await t.pumpAndSettle();
      expect(
        sent.any((f) => f.length > 1 && f[1] == offbandUiIntroDecline),
        isFalse,
        reason: 'accepting must not also decline',
      );
    });
  });
}
