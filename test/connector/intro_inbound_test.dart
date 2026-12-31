// #1401: INTRO_INBOUND 0x23, the frame that tells the HOLDING radio's client
// that somebody is waiting to be accepted. Everything else in #1267 talks to
// the sender's client; this is the recipient's half, and it is what #1398's
// request rows are built from.
//
// Frame, from #2327's PLAN.md section 3c on `firmware-base`:
//
//   [0xC5][0x23][pubkey:32][held][name_len][name]   a sender waiting
//   [0xC5][0x23][32 x 0x00][0][0]                   end of sweep
//
// The sweep is the radio's complete list and single frames are updates. On the
// 0x1F echo with signal=1 the client marks what it shows as unconfirmed, each
// frame confirms one, and the end marker drops the rest. That is how a request
// that ended while the app was away is cleared.
//
// 0x23 is claimed and not yet merged firmware-side: section 3c fixes the
// layout, F2 (#2494) allocates the number. See offband_subcode_registry_test.

import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/connector/offband_capability_advert.dart';
import 'package:meshcore_open/connector/offband_device_ui.dart';
import 'package:meshcore_open/connector/offband_dm_intro.dart';
import 'package:meshcore_open/services/app_debug_log_service.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// `[0xC5][0x23][key][held][name_len][name]`.
List<int> inboundFrame(int keyByte, int held, String name) => [
  cmdOffbandDeviceUi,
  offbandUiIntroInbound,
  ...List<int>.filled(32, keyByte),
  held,
  name.length,
  ...name.codeUnits,
];

/// The start-of-sweep marker: the same all-zero key with `held` 0xFF. Every
/// sweep opens with one (#1473).
List<int> get sweepStartFrame => [
  ...sweepEndFrame.sublist(0, 2 + 32),
  0xFF, // kInboundStartHeld; a literal so this still compiles on base
  0,
];

/// The end-of-sweep marker: an all-zero key, never a real sender.
const List<int> sweepEndFrame = [
  cmdOffbandDeviceUi,
  offbandUiIntroInbound,
  ...[
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
  ],
  0,
  0,
];

String keyHexFor(int keyByte) =>
    pubKeyToHex(Uint8List.fromList(List<int>.filled(32, keyByte)));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the frame parse', () {
    test('a waiting sender carries key, count and name', () {
      final parsed = parseIntroInbound(inboundFrame(0x11, 2, 'Alice'));
      final report = (parsed as IntroInboundSender).report;

      expect(report.publicKey, List<int>.filled(32, 0x11));
      expect(report.held, 2);
      expect(report.name, 'Alice');
      expect(report.isClear, isFalse);
    });

    test('held = 0 is a clear and carries no name', () {
      final parsed = parseIntroInbound(inboundFrame(0x11, 0, ''));
      final report = (parsed as IntroInboundSender).report;

      expect(report.isClear, isTrue);
      expect(report.name, isEmpty);
    });

    test('an all-zero key is the sweep marker, never a sender', () {
      // The one thing a caller must not get wrong: a report with a zero key
      // would be rendered as somebody waiting.
      expect(parseIntroInbound(sweepEndFrame), isA<IntroInboundSweepEnd>());
    });

    test('a name of 31 bytes is accepted and 32 is refused', () {
      expect(
        parseIntroInbound(inboundFrame(0x11, 1, 'a' * 31)),
        isA<IntroInboundSender>(),
      );
      expect(parseIntroInbound(inboundFrame(0x11, 1, 'a' * 32)), isNull);
    });

    test('a declared length running past the frame is refused, not '
        'truncated', () {
      // A half-read name is a different name, and this frame drives an Accept
      // button.
      final short = [
        cmdOffbandDeviceUi,
        offbandUiIntroInbound,
        ...List<int>.filled(32, 0x11),
        1,
        10,
        ...'abc'.codeUnits,
      ];
      expect(parseIntroInbound(short), isNull);
    });

    test('the name is passed through as sent, not NUL-trimmed', () {
      // Firmware says it is not NUL-terminated and not validated. Whatever is
      // inside name_len is the name.
      final parsed = parseIntroInbound(inboundFrame(0x11, 1, 'a b'));
      expect((parsed as IntroInboundSender).report.name, 'a b');
    });

    test('a short frame and another sub-code both yield null', () {
      expect(
        parseIntroInbound([cmdOffbandDeviceUi, offbandUiIntroInbound]),
        isNull,
      );
      expect(
        parseIntroInbound(inboundFrame(0x11, 1, 'A').sublist(0, 20)),
        isNull,
      );
      expect(
        parseIntroInbound([
          cmdOffbandDeviceUi,
          offbandUiIntroHeld,
          ...List<int>.filled(34, 0x11),
        ]),
        isNull,
      );
    });

    test('the radio fallback name is recognised, and Keymind\'s is not', () {
      // `intro-XXYYZZ` is the radio's invention when it has forgotten the
      // sender. `Unknown XXYYZZ` is Keymind's, and a sender can really sign
      // it, so it is a claim like any other name.
      expect(
        MeshCoreConnector.isIntroFallbackNameForTest('intro-4F1A27'),
        isTrue,
      );
      expect(
        MeshCoreConnector.isIntroFallbackNameForTest('intro-abc123'),
        isTrue,
      );
      expect(
        MeshCoreConnector.isIntroFallbackNameForTest('Unknown 4F1A27'),
        isFalse,
      );
      expect(
        MeshCoreConnector.isIntroFallbackNameForTest('intro-ZZZZZZ'),
        isFalse,
      );
      expect(MeshCoreConnector.isIntroFallbackNameForTest('Alice'), isFalse);
    });
  });

  group('the connector keeps the list', () {
    late OffbandDatabase db;
    late MeshCoreConnector connector;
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
      connector.setConnectedForTest();
    });

    tearDown(() async {
      BlobStore.clearTestOverride();
      await db.close();
    });

    List<int> advert(List<int> tags) => [
      cmdOffbandDeviceUi,
      offbandUiInfoGet,
      for (final t in tags) ...[t, 0x00],
    ];

    /// A radio advertising introductions, its settings read, and the opt-in
    /// echoed back with signal on, which is what starts a sweep.
    void advertiseAndOptIn() {
      connector.handleFrameForTest(
        Uint8List.fromList(advert([offbandInfoTagDmIntro])),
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

    test('a waiting sender appears, and a clear removes it', () {
      advertiseAndOptIn();

      connector.handleFrameForTest(inboundFrame(0x11, 1, 'Alice'));
      expect(connector.introRequests, hasLength(1));
      expect(connector.introRequests.single.name, 'Alice');
      expect(connector.introRequests.single.held, 1);

      connector.handleFrameForTest(inboundFrame(0x11, 0, ''));
      expect(connector.introRequests, isEmpty);
    });

    test('the sweep drops a request the radio no longer reports', () {
      advertiseAndOptIn();
      connector.handleFrameForTest(inboundFrame(0x11, 1, 'Alice'));
      connector.handleFrameForTest(inboundFrame(0x22, 1, 'Bob'));
      expect(connector.introRequests, hasLength(2));

      // A fresh connection's opt-in: the radio now reports only Bob, because
      // Alice's hold ended while we were away.
      connector.handleFrameForTest([
        cmdOffbandDeviceUi,
        offbandUiDmIntroSet,
        DmIntroMode.ask.stored,
        0x00,
      ]);
      connector.handleFrameForTest([
        cmdOffbandDeviceUi,
        offbandUiDmIntroSet,
        DmIntroMode.ask.stored,
        0x01,
      ]);
      connector.handleFrameForTest(sweepStartFrame);
      connector.handleFrameForTest(inboundFrame(0x22, 1, 'Bob'));
      connector.handleFrameForTest(sweepEndFrame);

      expect(connector.introRequests, hasLength(1));
      expect(connector.introRequests.single.name, 'Bob');
    });

    test('a sweep that confirms everything drops nothing', () {
      advertiseAndOptIn();
      connector.handleFrameForTest(inboundFrame(0x11, 1, 'Alice'));

      connector.handleFrameForTest([
        cmdOffbandDeviceUi,
        offbandUiDmIntroSet,
        DmIntroMode.ask.stored,
        0x00,
      ]);
      connector.handleFrameForTest([
        cmdOffbandDeviceUi,
        offbandUiDmIntroSet,
        DmIntroMode.ask.stored,
        0x01,
      ]);
      connector.handleFrameForTest(inboundFrame(0x11, 2, 'Alice'));
      connector.handleFrameForTest(sweepEndFrame);

      expect(connector.introRequests, hasLength(1));
      expect(
        connector.introRequests.single.held,
        2,
        reason: 'the sweep also updates the count',
      );
    });

    test('a known name survives the radio forgetting the sender', () {
      advertiseAndOptIn();
      connector.handleFrameForTest(inboundFrame(0x11, 1, 'Alice'));

      // The radio's pending list evicted her, so all it can offer now is its
      // own placeholder. Replacing a signed name with that loses the only
      // thing the user had to go on.
      connector.handleFrameForTest(inboundFrame(0x11, 1, 'intro-111111'));

      expect(connector.introRequests.single.name, 'Alice');
    });

    test('a real name DOES replace the placeholder', () {
      advertiseAndOptIn();
      connector.handleFrameForTest(inboundFrame(0x11, 1, 'intro-111111'));
      connector.handleFrameForTest(inboundFrame(0x11, 1, 'Alice'));

      expect(connector.introRequests.single.name, 'Alice');
    });

    test('a radio that does not advertise introductions is ignored, and the '
        'log names the gate', () {
      // The log line is what identifies WHICH branch refused. An empty list
      // alone would also be satisfied by a parse failure or a missing
      // capability, so this asserts the gate rather than merely its effect.
      final log = AppDebugLogService()..setEnabled(true);
      connector.setAppDebugLogServiceForTest(log);

      connector.handleFrameForTest(Uint8List.fromList(advert([])));
      connector.handleFrameForTest(inboundFrame(0x11, 1, 'Alice'));

      expect(connector.introRequests, isEmpty);
      expect(connector.supportsDmIntro, isFalse);
      expect(
        log.entries.map((e) => e.message),
        contains(contains('does not advertise DM introductions')),
      );
    });

    test('disconnect discards the list and the unconfirmed state', () async {
      advertiseAndOptIn();
      connector.handleFrameForTest(inboundFrame(0x11, 1, 'Alice'));
      expect(connector.introRequests, hasLength(1));

      await connector.disconnect();

      expect(
        connector.introRequests,
        isEmpty,
        reason:
            'the requests belong to that radio, and this is also what stops a '
            'sweep whose end marker never arrived from stranding rows',
      );
    });

    test('the sweep marker never becomes a request', () {
      advertiseAndOptIn();
      connector.handleFrameForTest(sweepEndFrame);
      expect(connector.introRequests, isEmpty);
    });
  });
}
