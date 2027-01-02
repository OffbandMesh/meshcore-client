import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/offband_capability_advert.dart';
import 'package:meshcore_open/connector/offband_device_ui.dart';
import 'package:meshcore_open/connector/offband_dm_intro.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/intro_request_announced_store.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// #1410: a waiting request raised no alert of any kind, so it was found by
/// happening to open the DMs screen.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late OffbandDatabase db;
  late MeshCoreConnector connector;
  late List<List<int>> sent;

  final selfKey = Uint8List.fromList(List<int>.filled(32, 0xAA));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    db = OffbandDatabase(NativeDatabase.memory());
    BlobStore.overrideForTest(BlobStore(db));

    sent = [];
    connector = MeshCoreConnector();
    connector.sendFrameOverrideForTest = (d) => sent.add(d.toList());
    connector.setSelfPublicKeyForTest(selfKey);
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

  /// The all-zero-key start-of-sweep marker: `held` 0xFF. Every sweep opens
  /// with one (#1473).
  List<int> sweepStart() => [
    respCodeOffbandDeviceUi,
    offbandUiIntroInbound,
    ...List<int>.filled(32, 0x00),
    0xFF, // kInboundStartHeld; a literal so this still compiles on base
    0,
  ];

  /// The all-zero-key end-of-sweep marker.
  List<int> sweepEnd() => [
    respCodeOffbandDeviceUi,
    offbandUiIntroInbound,
    ...List<int>.filled(32, 0x00),
    0,
    0,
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

  group('the DMs dot', () {
    test('counts a waiting request, which no unread map holds', () {
      // The gap: a held introduction is neither a contact nor a message, so
      // the unread total it used to read was always zero for requests.
      advertiseAndOptIn();
      expect(connector.dmsBadgeCount, 0);

      connector.handleFrameForTest(inbound(0x11, 'Alice'));
      expect(connector.dmsBadgeCount, 1);

      connector.handleFrameForTest(inbound(0x22, 'Bob'));
      expect(connector.dmsBadgeCount, 2);
    });

    test('a cleared request stops counting', () {
      advertiseAndOptIn();
      connector.handleFrameForTest(inbound(0x11, 'Alice'));
      connector.handleFrameForTest(inbound(0x11, '', held: 0));
      expect(connector.dmsBadgeCount, 0);
    });

    test('a request the sweep drops stops counting', () {
      advertiseAndOptIn();
      connector.handleFrameForTest(inbound(0x11, 'Alice'));

      // A later sweep that does not re-offer Alice means she is no longer
      // held, so the end marker drops her.
      advertiseAndOptIn();
      connector.handleFrameForTest(sweepStart());
      connector.handleFrameForTest(sweepEnd());
      expect(connector.dmsBadgeCount, 0);
    });
  });

  group('announcing a request', () {
    /// Every alert actually raised. Counting these, rather than the set of
    /// announced keys, is what catches a lost once-only guard: a Set swallows
    /// a double add, but a second alert is the thing the user feels.
    List<String> alerts() {
      final raised = <String>[];
      connector.introRequestAlertProbeForTest = (key, name) =>
          raised.add('$name/${key.substring(0, 4)}');
      return raised;
    }

    test('a new sender is alerted once, not on every frame', () {
      // The radio repeats a held sender on every sweep. One alert per sender.
      final raised = alerts();
      advertiseAndOptIn();
      connector.handleFrameForTest(inbound(0x11, 'Alice'));
      connector.handleFrameForTest(inbound(0x11, 'Alice'));
      connector.handleFrameForTest(inbound(0x11, 'Alice', held: 2));

      expect(raised, ['Alice/1111']);
    });

    test('each sender is alerted in its own right', () {
      final raised = alerts();
      advertiseAndOptIn();
      connector.handleFrameForTest(inbound(0x11, 'Alice'));
      connector.handleFrameForTest(inbound(0x22, 'Bob'));
      expect(raised, ['Alice/1111', 'Bob/2222']);
    });

    test('a sender that clears and asks again is alerted both times', () {
      final raised = alerts();
      advertiseAndOptIn();
      connector.handleFrameForTest(inbound(0x11, 'Alice'));
      connector.handleFrameForTest(inbound(0x11, '', held: 0));
      connector.handleFrameForTest(inbound(0x11, 'Alice'));
      expect(raised, ['Alice/1111', 'Alice/1111']);
    });

    test(
      'the announcement is written down, so a reconnect stays quiet',
      () async {
        // The radio re-offers every sender it still holds after a full sync.
        // Without persistence that re-offer reads as new and alerts again, on
        // every reconnect, for a stranger the user has already seen.
        advertiseAndOptIn();
        connector.handleFrameForTest(inbound(0x11, 'Alice'));

        final store = IntroRequestAnnouncedStore()
          ..setPublicKeyHex = connector.selfPublicKeyHex;
        await Future<void>.delayed(const Duration(milliseconds: 50));

        final stored = await store.load();
        expect(stored, hasLength(1));
        expect(
          stored.single.startsWith('1111'),
          isTrue,
          reason: 'the key of the sender announced',
        );
      },
    );

    test(
      'a reconnect that re-offers the same sender raises no second alert',
      () async {
        // The real reconnect, not just the write: a second connector on the same
        // radio loads what the first announced and must stay quiet. Asserting
        // the stored set only proves save() ran; it would still pass if the
        // load were dropped and every reconnect alerted again.
        advertiseAndOptIn();
        connector.handleFrameForTest(inbound(0x11, 'Alice'));
        await Future<void>.delayed(const Duration(milliseconds: 50));

        final reconnected = MeshCoreConnector();
        addTearDown(reconnected.dispose);
        reconnected.sendFrameOverrideForTest = (d) => sent.add(d.toList());
        reconnected.setSelfPublicKeyForTest(selfKey);
        reconnected.wireMessageStoreForTest();
        reconnected.setConnectedForTest();
        await Future<void>.delayed(const Duration(milliseconds: 50));

        final raised = <String>[];
        reconnected.introRequestAlertProbeForTest = (key, name) =>
            raised.add(name);

        reconnected.handleFrameForTest(
          Uint8List.fromList([
            cmdOffbandDeviceUi,
            offbandUiInfoGet,
            offbandInfoTagDmIntro,
            0x00,
          ]),
        );
        reconnected.handleFrameForTest([
          cmdOffbandDeviceUi,
          offbandUiDmIntroGet,
          DmIntroMode.ask.stored,
          0x00,
        ]);
        reconnected.handleFrameForTest([
          cmdOffbandDeviceUi,
          offbandUiDmIntroSet,
          DmIntroMode.ask.stored,
          0x01,
        ]);
        reconnected.handleFrameForTest(inbound(0x11, 'Alice'));

        expect(raised, isEmpty, reason: 'already announced on this radio');
        expect(
          reconnected.dmsBadgeCount,
          1,
          reason: 'still waiting, so the dot still shows it',
        );
      },
    );

    test('a sweep drop forgets the announcement, so asking again alerts', () {
      // Expiring on the radio is not the same frame as clearing: the sender
      // simply is not re-offered, and the end marker drops it. Keeping the
      // announced key would silence that sender forever.
      final raised = alerts();
      advertiseAndOptIn();
      connector.handleFrameForTest(inbound(0x11, 'Alice'));

      advertiseAndOptIn();
      connector.handleFrameForTest(sweepStart());
      connector.handleFrameForTest(sweepEnd());
      expect(connector.announcedRequestsForTest, isEmpty);

      connector.handleFrameForTest(inbound(0x11, 'Alice'));
      expect(raised, ['Alice/1111', 'Alice/1111']);
    });

    test('a sender whose request clears can be announced again later', () {
      // Declined or expired, then asking again, is a new event.
      advertiseAndOptIn();
      connector.handleFrameForTest(inbound(0x11, 'Alice'));
      expect(connector.announcedRequestsForTest, hasLength(1));

      connector.handleFrameForTest(inbound(0x11, '', held: 0));
      expect(
        connector.announcedRequestsForTest,
        isEmpty,
        reason: 'no longer held, so no longer announced',
      );

      connector.handleFrameForTest(inbound(0x11, 'Alice'));
      expect(connector.announcedRequestsForTest, hasLength(1));
    });

    test('a radio that does not advertise introductions announces nothing', () {
      // No opt-in, so the frame is ignored outright and nothing is recorded.
      connector.handleFrameForTest(inbound(0x11, 'Alice'));
      expect(connector.announcedRequestsForTest, isEmpty);
      expect(connector.dmsBadgeCount, 0);
    });
  });
}
