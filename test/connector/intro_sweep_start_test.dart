import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/offband_capability_advert.dart';
import 'package:meshcore_open/connector/offband_device_ui.dart';
import 'package:meshcore_open/connector/offband_dm_intro.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// #1473: every `0x23` sweep opens with a start marker, an all-zero key with
/// `held` 0xFF. The client read any all-zero key as the END marker, so the
/// frame that announces the sweep dropped every request the sweep was about
/// to re-offer, and announced each one again as new.
///
/// Firmware is the authority: `kInboundStartHeld = 0xFF` in
/// `src/helpers/IntroOffer.h`, emitted by `encodeInboundStart`, and the
/// sequence is documented in `OffbandConfigProtocol.h`
/// (OffbandMesh/meshcore-firmware#2495, commit 38fff65b).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late OffbandDatabase db;
  late MeshCoreConnector connector;

  final selfKey = Uint8List.fromList(List<int>.filled(32, 0xAA));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    db = OffbandDatabase(NativeDatabase.memory());
    BlobStore.overrideForTest(BlobStore(db));

    connector = MeshCoreConnector();
    connector.sendFrameOverrideForTest = (_) {};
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

  /// An all-zero key with the given `held`, which is how both markers are
  /// built. 0xFF opens a sweep, 0 closes it.
  List<int> marker(int held) => [
    respCodeOffbandDeviceUi,
    offbandUiIntroInbound,
    ...List<int>.filled(32, 0x00),
    held,
    0,
  ];

  List<int> sweepStart() => marker(0xFF);
  List<int> sweepEnd() => marker(0x00);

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

  /// The opt-in a reconnect sends: signal off as the radio reports it, then
  /// on. Every sweep follows one of these, which is the sequence the bug was
  /// reported from: it is what marked the shown requests unconfirmed, so the
  /// start marker read as an end marker then wiped them.
  void reOptIn() {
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

  group('reading the markers apart', () {
    test('held 0xFF on an all-zero key is the start of a sweep', () {
      expect(parseIntroInbound(sweepStart()), isA<IntroInboundSweepStart>());
    });

    test('held 0 on an all-zero key is still the end of a sweep', () {
      expect(parseIntroInbound(sweepEnd()), isA<IntroInboundSweepEnd>());
    });

    test('an all-zero key with any other held is refused, not guessed', () {
      // Neither marker, and not a sender either: a zero key is nobody. Reading
      // it as the end would wipe the list on a frame we do not understand,
      // which is exactly the failure this issue is about.
      expect(parseIntroInbound(marker(0x01)), isNull);
      expect(parseIntroInbound(marker(0x7F)), isNull);
    });

    test('a real sender is unaffected', () {
      final parsed = parseIntroInbound(inbound(0x11, 'Alice'));
      expect(parsed, isA<IntroInboundSender>());
      expect((parsed! as IntroInboundSender).report.name, 'Alice');
    });
  });

  group('a sweep over a shown request', () {
    test(
      'the start marker does not drop the requests it is about to offer',
      () {
        advertiseAndOptIn();
        connector.handleFrameForTest(inbound(0x11, 'Alice'));
        expect(connector.introRequests, hasLength(1));

        reOptIn();
        connector.handleFrameForTest(sweepStart());

        expect(
          connector.introRequests,
          hasLength(1),
          reason: 'the sweep has not said anything about Alice yet',
        );
      },
    );

    test('a full sweep keeps a sender it re-offers', () {
      advertiseAndOptIn();
      connector.handleFrameForTest(inbound(0x11, 'Alice'));

      reOptIn();
      connector.handleFrameForTest(sweepStart());
      connector.handleFrameForTest(inbound(0x11, 'Alice'));
      connector.handleFrameForTest(sweepEnd());

      expect(connector.introRequests, hasLength(1));
      expect(connector.dmsBadgeCount, 1);
    });

    test('a sweep that no longer offers a sender drops it at the end', () {
      // The drop still has to work: the start marker is what marks the shown
      // requests unconfirmed now, so an empty sweep clears the list.
      advertiseAndOptIn();
      connector.handleFrameForTest(inbound(0x11, 'Alice'));

      reOptIn();
      connector.handleFrameForTest(sweepStart());
      connector.handleFrameForTest(sweepEnd());

      expect(connector.introRequests, isEmpty);
      expect(connector.dmsBadgeCount, 0);
    });

    test('a re-offered sender raises no second alert', () {
      // What the user felt: a sweep follows every connect, so a request wiped
      // at the start marker was announced again as new every single time.
      final raised = <String>[];
      connector.introRequestAlertProbeForTest = (key, name) => raised.add(name);

      advertiseAndOptIn();
      connector.handleFrameForTest(inbound(0x11, 'Alice'));
      expect(raised, ['Alice']);

      reOptIn();
      connector.handleFrameForTest(sweepStart());
      connector.handleFrameForTest(inbound(0x11, 'Alice'));
      connector.handleFrameForTest(sweepEnd());

      expect(raised, ['Alice'], reason: 'the same request, not a new one');
    });

    test('a stale opt-in echo mid-sweep does not unconfirm what was named', () {
      // A guard, not a regression: this passed before the fix as well, since
      // the old marking only fired on a signal off-to-on transition. It is
      // here because moving the marking onto the start marker is what makes it
      // structurally true, whatever echoes arrive mid-sweep.
      advertiseAndOptIn();
      connector.handleFrameForTest(inbound(0x11, 'Alice'));

      reOptIn();
      connector.handleFrameForTest(sweepStart());
      connector.handleFrameForTest(inbound(0x11, 'Alice'));
      connector.handleFrameForTest([
        cmdOffbandDeviceUi,
        offbandUiDmIntroSet,
        DmIntroMode.ask.stored,
        0x01,
      ]);
      connector.handleFrameForTest(sweepEnd());

      expect(connector.introRequests, hasLength(1));
    });

    test('a marker is still a marker when it carries a stray name_len', () {
      // Tolerated on purpose, as the 0x20 report's trailing bytes are: the
      // name field of a marker is not read, and a firmware that one day
      // appends a field should not have its sweep stop being understood.
      final start = marker(introInboundStartHeld)..[35] = 3;
      expect(
        parseIntroInbound([...start, 1, 2, 3]),
        isA<IntroInboundSweepStart>(),
      );
    });
  });

  group('a sweep that restarts or is abandoned', () {
    test('a second start marker mid-sweep re-offers rather than drops', () {
      // Real sequence: a notice the radio had to drop restarts the sweep.
      // Firmware's InboundNotices.changed() calls sweep(), which owes the
      // start marker again and walks the COMPLETE held list, so the sender
      // already named this sweep is named again.
      advertiseAndOptIn();
      connector.handleFrameForTest(inbound(0x11, 'Alice'));
      connector.handleFrameForTest(inbound(0x22, 'Bob'));

      reOptIn();
      connector.handleFrameForTest(sweepStart());
      connector.handleFrameForTest(inbound(0x11, 'Alice'));
      // The radio starts over here, before it got to Bob.
      connector.handleFrameForTest(sweepStart());
      connector.handleFrameForTest(inbound(0x11, 'Alice'));
      connector.handleFrameForTest(inbound(0x22, 'Bob'));
      connector.handleFrameForTest(sweepEnd());

      expect(connector.introRequests, hasLength(2));
    });

    test('an abandoned sweep leaves the requests alone', () {
      // Turning the signal off stops the radio's sweep where it stands:
      // setSignal(false) clears its queue and sends no end marker. Nothing
      // client-side may drop a request on the strength of a sweep that was
      // abandoned part-way.
      advertiseAndOptIn();
      connector.handleFrameForTest(inbound(0x11, 'Alice'));

      reOptIn();
      connector.handleFrameForTest(sweepStart());
      connector.handleFrameForTest([
        cmdOffbandDeviceUi,
        offbandUiDmIntroSet,
        DmIntroMode.ask.stored,
        0x00,
      ]);

      expect(connector.introRequests, hasLength(1));
    });

    test('a start marker this build cannot read purges nothing', () {
      // The fail-safe direction, and its cost, both stated: a marker byte we
      // cannot read means no sweep is recognised, so a request that is really
      // gone stays on screen until the next sweep. That beats resolving an
      // unknown byte to "end" and hiding a request that is waiting. The
      // connector logs the frame it could not read.
      advertiseAndOptIn();
      connector.handleFrameForTest(inbound(0x11, 'Alice'));

      reOptIn();
      connector.handleFrameForTest(marker(0x07));
      connector.handleFrameForTest(sweepEnd());

      expect(
        connector.introRequests,
        hasLength(1),
        reason:
            'nothing was marked unconfirmed, so the end marker had nothing '
            'to drop',
      );
    });
  });
}
