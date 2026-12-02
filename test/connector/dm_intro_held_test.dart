// #1384/#1388/#1389, epic #1267: the connector end of single-key DM
// introductions -- the capability gate, the per-connection opt-in, and the two
// unsolicited reports turning into the new message states.
//
// The contract is firmware's, reserved by OffbandMesh/meshcore-firmware#2432
// (PR #2433) under advert tag 0x09. `[verified: 2026-12-02, gh pr diff 2433]`
//
// What these tests are really defending:
//
//   - A radio without tag 0x09 must behave EXACTLY as it does today. That is
//     the owner's capability split and #2327's hard constraint 2, and it is a
//     promise about a stock radio, so it is asserted by what goes on the wire
//     (nothing) rather than by a return value.
//   - The opt-in must carry the radio's OWN mode back. `mode` is a
//     recipient-side setting a user can set on the device; a client that sent
//     a mode of its own choosing would silently overwrite it.
//   - A report is correlated by the ack hash the radio quotes, never by
//     contact. An earlier draft of this path correlated by contact prefix and
//     attempt number, which is a guess whenever anything is in flight.

import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/connector/offband_capability_advert.dart';
import 'package:meshcore_open/connector/offband_device_ui.dart';
import 'package:meshcore_open/connector/offband_dm_intro.dart';
import 'package:meshcore_open/models/contact.dart';
import 'package:meshcore_open/models/message.dart';
import 'package:meshcore_open/services/app_debug_log_service.dart';
import 'package:meshcore_open/services/message_retry_service.dart';
import 'package:meshcore_open/services/path_history_service.dart';
import 'package:meshcore_open/services/storage_service.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

const int _ackHash = 0x12345678;

/// `[0x12345678]` little-endian, as the radio writes it.
const List<int> _ackLE = [0x78, 0x56, 0x34, 0x12];

final Uint8List _recipientKey = Uint8List.fromList(
  List<int>.generate(32, (i) => i + 1),
);

Contact _contact() => Contact(
  publicKey: _recipientKey,
  receivedName: 'Unproven',
  type: advTypeChat,
  pathLength: -1,
  path: Uint8List(0),
  lastSeen: DateTime.now(),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late OffbandDatabase db;
  late MeshCoreConnector connector;
  late MessageRetryService retry;
  late AppDebugLogService log;
  late List<List<int>> sent;
  late List<Message> updates;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    db = OffbandDatabase(NativeDatabase.memory());
    BlobStore.overrideForTest(BlobStore(db));

    sent = [];
    updates = [];
    retry = MessageRetryService()..setMinAckWindowForTest(1);
    log = AppDebugLogService()..setEnabled(true);
    connector = MeshCoreConnector();
    connector.initialize(
      retryService: retry,
      pathHistoryService: PathHistoryService(StorageService()),
      appDebugLogService: log,
    );
    // AFTER the connector, deliberately: `MeshCoreConnector.initialize`
    // re-initializes the retry service with its own config, so a config
    // installed before this point is replaced and every status update would go
    // to the connector's own store instead of here. The connector keeps its
    // reference to this same instance, which is what the dispatch under test
    // needs; only the callbacks are ours.
    retry.initialize(
      RetryServiceConfig(
        sendMessage: (_, _, _, _) async {},
        addMessage: (_, _) {},
        updateMessage: updates.add,
        clearContactPath: (_) {},
      ),
    );
    connector.sendFrameOverrideForTest = (data) => sent.add(data.toList());
    connector.setConnectedForTest();
  });

  tearDown(() async {
    retry.dispose();
    BlobStore.clearTestOverride();
    await db.close();
  });

  /// A `0xC5 0x1C` advert reply carrying [tags] as zero-length records.
  List<int> advert(List<int> tags) => [
    cmdOffbandDeviceUi,
    offbandUiInfoGet,
    for (final t in tags) ...[t, 0x00],
  ];

  bool sentSub(int sub) => sent.any(
    (f) => f.length >= 2 && f[0] == cmdOffbandDeviceUi && f[1] == sub,
  );

  List<int>? frameWithSub(int sub) => sent.cast<List<int>?>().firstWhere(
    (f) =>
        f != null && f.length >= 2 && f[0] == cmdOffbandDeviceUi && f[1] == sub,
    orElse: () => null,
  );

  String lastLog() => log.entries.isEmpty ? '' : log.entries.last.message;

  bool loggedContaining(String needle) =>
      log.entries.any((e) => e.message.contains(needle));

  /// A radio that advertises introductions, with its settings answered.
  void advertiseIntro({DmIntroMode mode = DmIntroMode.ask}) {
    connector.handleFrameForTest(
      Uint8List.fromList(advert([offbandInfoTagDmIntro])),
    );
    connector.handleFrameForTest([
      cmdOffbandDeviceUi,
      offbandUiDmIntroGet,
      mode.stored,
      0x00,
    ]);
  }

  /// One DM in flight to [_contact], confirmed by the radio with [_ackHash],
  /// which is the point at which a held-introduction report can arrive.
  Future<String> sendOne() async {
    await retry.sendMessageWithRetry(contact: _contact(), text: 'hi');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    retry.updateMessageFromSent(_ackHash, 1);
    return updates.last.messageId;
  }

  group('the capability gate is the advert tag', () {
    test('a radio advertising nothing does not support introductions', () {
      connector.handleFrameForTest(Uint8List.fromList(advert([])));
      expect(connector.supportsDmIntro, isFalse);
    });

    test('tag 0x09 is what turns it on', () {
      connector.handleFrameForTest(
        Uint8List.fromList(advert([offbandInfoTagDmIntro])),
      );
      expect(connector.supportsDmIntro, isTrue);
    });

    test('another tag does not turn it on', () {
      // Specifically not TAG_CLI_REPLY_CONT (0x08), the tag immediately below
      // it, nor the indicator tags.
      connector.handleFrameForTest(
        Uint8List.fromList(
          advert([0x08, offbandInfoTagDisplayControl, offbandInfoTagCliLocal]),
        ),
      );
      expect(connector.supportsDmIntro, isFalse);
    });

    test('a radio that predates the advert does not support it', () {
      // [0xC5][0x7F][0x05] to our zero-payload 0x1C request. This is the
      // NORMAL case for everything shipped so far, and it must leave the whole
      // feature invisible rather than half-on.
      connector.handleFrameForTest([
        cmdOffbandDeviceUi,
        offbandUiErr,
        offbandUiErrReasonMalformed,
      ]);
      expect(connector.supportsDmIntro, isFalse);
      expect(connector.dmIntroSettings, isNull);
    });

    test('settings are null until the radio answers, which is not "off"', () {
      connector.handleFrameForTest(
        Uint8List.fromList(advert([offbandInfoTagDmIntro])),
      );
      expect(connector.supportsDmIntro, isTrue);
      expect(
        connector.dmIntroSettings,
        isNull,
        reason: 'capability and value are separate questions',
      );
    });
  });

  group('the per-connection opt-in', () {
    test('the advert drives the GET, because the tag is its gate', () {
      connector.handleFrameForTest(
        Uint8List.fromList(advert([offbandInfoTagDmIntro])),
      );
      expect(sentSub(offbandUiDmIntroGet), isTrue);
    });

    test('no GET is sent to a radio without the tag', () {
      connector.handleFrameForTest(Uint8List.fromList(advert([])));
      expect(sentSub(offbandUiDmIntroGet), isFalse);
    });

    test("the opt-in SET carries the radio's own mode, unchanged", () {
      // The reason this is not "write mode=ask, signal=1": mode is a
      // recipient-side setting the user may have set on the device itself.
      //
      // A FRESH connector per mode, not a loop over one: the opt-in fires
      // once per connection by design, so re-advertising to the same
      // connector correctly sends nothing the second time and the loop would
      // have proven only the first mode.
      for (final mode in DmIntroMode.values) {
        final rigSent = <List<int>>[];
        final rig = MeshCoreConnector();
        rig.sendFrameOverrideForTest = (data) => rigSent.add(data.toList());
        rig.setConnectedForTest();
        addTearDown(rig.dispose);

        rig.handleFrameForTest(
          Uint8List.fromList(advert([offbandInfoTagDmIntro])),
        );
        rig.handleFrameForTest([
          cmdOffbandDeviceUi,
          offbandUiDmIntroGet,
          mode.stored,
          0x00,
        ]);

        expect(
          rigSent.firstWhere(
            (f) => f.length >= 2 && f[1] == offbandUiDmIntroSet,
            orElse: () => const [],
          ),
          [cmdOffbandDeviceUi, offbandUiDmIntroSet, mode.stored, 0x01],
          reason: 'mode ${mode.name} must survive the opt-in untouched',
        );
      }
    });

    test(
      'a reconnect re-sends the opt-in, because the radio cleared it',
      () async {
        advertiseIntro();
        expect(sentSub(offbandUiDmIntroSet), isTrue);
        expect(connector.dmIntroSettings, isNotNull);

        // The radio resets its signal flag on every new connection, so the
        // client's memory of the opt-in has to die with the connection too --
        // otherwise the next connection silently has no held-introduction
        // reporting and nothing says so.
        await connector.disconnect();
        expect(connector.supportsDmIntro, isFalse);
        expect(connector.dmIntroSettings, isNull);

        sent.clear();
        connector.setConnectedForTest();
        advertiseIntro();
        expect(sentSub(offbandUiDmIntroGet), isTrue);
        expect(sentSub(offbandUiDmIntroSet), isTrue);
      },
    );

    test('no SET goes out before the radio has reported its mode', () {
      // There is one SET for the pair, so writing the signal flag before the
      // GET answered would mean inventing a mode.
      connector.handleFrameForTest(
        Uint8List.fromList(advert([offbandInfoTagDmIntro])),
      );
      expect(sentSub(offbandUiDmIntroSet), isFalse);
      expect(loggedContaining('must not invent one'), isFalse);

      // Asking for it explicitly in that state says why it was suppressed
      // rather than guessing.
      connector.enableDmIntroSignals();
      expect(loggedContaining('must not invent one'), isTrue);
    });

    test('a radio that already has the flag set is not written to', () {
      connector.handleFrameForTest(
        Uint8List.fromList(advert([offbandInfoTagDmIntro])),
      );
      connector.handleFrameForTest([
        cmdOffbandDeviceUi,
        offbandUiDmIntroGet,
        DmIntroMode.ask.stored,
        0x01,
      ]);
      expect(sentSub(offbandUiDmIntroSet), isFalse);
      expect(connector.dmIntroSettings!.signalEnabled, isTrue);
    });

    test('the echo does not start a second opt-in', () {
      // A radio answering the echo with the flag still clear must not be
      // traded frames forever: one attempt, then a line saying it did not
      // take. Diagnostics must not become the outage.
      advertiseIntro();
      final first = sent
          .where((f) => f.length >= 2 && f[1] == offbandUiDmIntroSet)
          .length;
      expect(first, 1);

      connector.handleFrameForTest([
        cmdOffbandDeviceUi,
        offbandUiDmIntroSet,
        DmIntroMode.ask.stored,
        0x00,
      ]);
      final after = sent
          .where((f) => f.length >= 2 && f[1] == offbandUiDmIntroSet)
          .length;
      expect(after, 1);
      expect(
        loggedContaining('still reports signal off'),
        isTrue,
        reason: 'an inert connection must say so, never silently',
      );
    });

    test('calling the opt-in again on the same connection sends nothing', () {
      // The guard inside the send itself, not the one on the reply path. Both
      // exist and they are not the same guard: the reply path stops the radio
      // and the client trading frames, and this one stops a second caller --
      // a settings screen, a reconcile, a retry -- from writing the flag the
      // radio already has. Removing the reply-path check alone leaves this
      // test green, which is why this one is here.
      advertiseIntro();
      final once = sent
          .where((f) => f.length >= 2 && f[1] == offbandUiDmIntroSet)
          .length;
      expect(once, 1);

      connector.enableDmIntroSignals();
      connector.enableDmIntroSignals();

      expect(
        sent.where((f) => f.length >= 2 && f[1] == offbandUiDmIntroSet).length,
        1,
      );
    });

    test('a mode change before the GET answered is refused, not sent with '
        'signal cleared', () {
      // One SET carries both values, so a mode write that guessed the flag
      // would send signal = 0 and silently turn the reports off for the whole
      // connection. The mirror of the mode rule, in the other direction.
      connector.handleFrameForTest(
        Uint8List.fromList(advert([offbandInfoTagDmIntro])),
      );
      sent.clear();

      connector.setDmIntroMode(DmIntroMode.auto);

      expect(sentSub(offbandUiDmIntroSet), isFalse);
      expect(loggedContaining('must not clear it'), isTrue);
    });

    test('a mode change preserves the signal flag already negotiated', () {
      advertiseIntro(mode: DmIntroMode.ask);
      connector.handleFrameForTest([
        cmdOffbandDeviceUi,
        offbandUiDmIntroSet,
        DmIntroMode.ask.stored,
        0x01,
      ]);
      sent.clear();

      connector.setDmIntroMode(DmIntroMode.off);
      expect(frameWithSub(offbandUiDmIntroSet), [
        cmdOffbandDeviceUi,
        offbandUiDmIntroSet,
        DmIntroMode.off.stored,
        0x01,
      ]);
    });

    test('a decline carries the key and nothing else', () {
      advertiseIntro();
      sent.clear();
      connector.declineIntroduction(_recipientKey);
      expect(frameWithSub(offbandUiIntroDecline), [
        cmdOffbandDeviceUi,
        offbandUiIntroDecline,
        ..._recipientKey,
      ]);
    });

    test('a radio without the tag is sent no SET and no DECLINE', () {
      // The promise about a stock radio, asserted at the wire.
      connector.handleFrameForTest(Uint8List.fromList(advert([])));
      connector.setDmIntroMode(DmIntroMode.auto);
      connector.declineIntroduction(_recipientKey);
      connector.enableDmIntroSignals();
      expect(sentSub(offbandUiDmIntroSet), isFalse);
      expect(sentSub(offbandUiIntroDecline), isFalse);
    });

    test('a 0x7F refusal while the write is outstanding is attributed to '
        'this surface', () {
      advertiseIntro();
      connector.handleFrameForTest([cmdOffbandDeviceUi, offbandUiErr, 0x01]);
      expect(connector.deviceUiErrorSurface, DeviceUiSurface.dmIntro);
      expect(connector.deviceUiError, isNotNull);
    });
  });

  group('a held report moves the message it names', () {
    test(
      'it reaches awaiting-acceptance through the frame, end to end',
      () async {
        advertiseIntro();
        final id = await sendOne();

        connector.handleFrameForTest([
          cmdOffbandDeviceUi,
          offbandUiIntroHeld,
          ..._ackLE,
        ]);

        expect(updates.last.messageId, id);
        expect(updates.last.status, MessageStatus.awaitingAcceptance);
      },
    );

    test('a report from a radio without the tag is ignored, and the log '
        'names the gate', () async {
      connector.handleFrameForTest(Uint8List.fromList(advert([])));
      await sendOne();

      final held = connector.handleIntroHeld(_ackHash);

      expect(held, isFalse);
      expect(
        lastLog(),
        contains('does not advertise DM introductions'),
        reason:
            'the capability gate must be the thing that refused, not the '
            'lookup behind it -- a bare false would pass either way',
      );
      expect(updates.last.status, MessageStatus.sent);
    });

    test('a report for an ack nothing expects changes nothing', () async {
      advertiseIntro();
      await sendOne();

      expect(connector.handleIntroHeld(0xDEADBEEF), isFalse);
      expect(loggedContaining('matches no outstanding message'), isTrue);
      expect(updates.last.status, MessageStatus.sent);
    });

    test('a short frame is not dispatched as a report', () async {
      advertiseIntro();
      await sendOne();

      connector.handleFrameForTest([
        cmdOffbandDeviceUi,
        offbandUiIntroHeld,
        0x78,
      ]);

      expect(updates.last.status, MessageStatus.sent);
      expect(loggedContaining('0xC5 reply not understood'), isTrue);
    });
  });

  group('a revoked report resolves the hold', () {
    test('it reaches not-accepted with the reason, end to end', () async {
      advertiseIntro();
      await sendOne();
      connector.handleFrameForTest([
        cmdOffbandDeviceUi,
        offbandUiIntroHeld,
        ..._ackLE,
      ]);

      connector.handleFrameForTest([
        cmdOffbandDeviceUi,
        offbandUiIntroRevoked,
        ..._ackLE,
        IntroRevokedReason.declined.stored,
      ]);

      expect(updates.last.status, MessageStatus.notAccepted);
      expect(updates.last.introRevokedReason, IntroRevokedReason.declined);
    });

    test(
      'a revoke whose held report never arrived still resolves it',
      () async {
        // A dropped 0x20, or a reconnect between the two frames.
        advertiseIntro();
        await sendOne();
        expect(updates.last.status, MessageStatus.sent);

        connector.handleFrameForTest([
          cmdOffbandDeviceUi,
          offbandUiIntroRevoked,
          ..._ackLE,
          IntroRevokedReason.blocked.stored,
        ]);

        expect(updates.last.status, MessageStatus.notAccepted);
        expect(updates.last.introRevokedReason, IntroRevokedReason.blocked);
      },
    );

    test('an unknown reason still resolves it, with no reason shown', () async {
      advertiseIntro();
      await sendOne();
      connector.handleFrameForTest([
        cmdOffbandDeviceUi,
        offbandUiIntroHeld,
        ..._ackLE,
      ]);

      connector.handleFrameForTest([
        cmdOffbandDeviceUi,
        offbandUiIntroRevoked,
        ..._ackLE,
        0x63,
      ]);

      expect(updates.last.status, MessageStatus.notAccepted);
      expect(updates.last.introRevokedReason, isNull);
      expect(loggedContaining('unknown(0x63)'), isTrue);
    });

    test('a revoke from a radio without the tag is ignored', () async {
      connector.handleFrameForTest(Uint8List.fromList(advert([])));
      await sendOne();

      final revoked = connector.handleIntroRevoked(
        const IntroRevokedReport(
          ackHash: _ackHash,
          reason: IntroRevokedReason.declined,
          rawReason: 3,
        ),
      );

      expect(revoked, isFalse);
      expect(lastLog(), contains('does not advertise DM introductions'));
      expect(updates.last.status, MessageStatus.sent);
    });

    test('a revoke for an unknown ack creates nothing', () async {
      advertiseIntro();
      await sendOne();

      connector.handleFrameForTest([
        cmdOffbandDeviceUi,
        offbandUiIntroRevoked,
        0xEF,
        0xBE,
        0xAD,
        0xDE,
        IntroRevokedReason.expired.stored,
      ]);

      expect(updates.last.status, MessageStatus.sent);
      expect(loggedContaining('matches no outstanding message'), isTrue);
    });

    test('an acceptance after a held report still delivers', () async {
      // The ordinary PUSH_CODE_SEND_CONFIRMED path, unchanged: delivery needs
      // no new frame, which is the cheap half of the owner's option B.
      advertiseIntro();
      await sendOne();
      connector.handleFrameForTest([
        cmdOffbandDeviceUi,
        offbandUiIntroHeld,
        ..._ackLE,
      ]);
      expect(updates.last.status, MessageStatus.awaitingAcceptance);

      retry.handleAckReceived(_ackHash, 5000);

      expect(updates.last.status, MessageStatus.delivered);
    });
  });

  // The bound is a Timer, and a Timer dies with the process. Found by walking
  // the interleavings this change can produce rather than by a test failing:
  // closing the app while a DM awaited acceptance used to leave it claiming
  // "waiting for them to accept" forever, which is the permanent lie the bound
  // exists to prevent and a direct breach of #1267's acceptance criteria.
  group('a hold the app was closed through still resolves', () {
    Message held(Duration age) => Message(
      senderKey: _recipientKey,
      text: 'hi',
      timestamp: DateTime.now().subtract(age),
      isOutgoing: true,
      messageId: 'm-${age.inHours}',
      status: MessageStatus.awaitingAcceptance,
      sentAt: DateTime.now().subtract(age),
    );

    test('one older than the bound reads back as not accepted', () {
      final out = connector.resolveStaleIntroHoldsForTest([
        held(const Duration(hours: 25)),
      ]);
      expect(out.single.status, MessageStatus.notAccepted);
      expect(
        out.single.introRevokedReason,
        isNull,
        reason: 'a timeout knows nothing about why; only the radio can say',
      );
    });

    test('one inside the bound is left alone', () {
      final out = connector.resolveStaleIntroHoldsForTest([
        held(const Duration(hours: 2)),
      ]);
      expect(out.single.status, MessageStatus.awaitingAcceptance);
    });

    test('it touches nothing else', () {
      final other = Message(
        senderKey: _recipientKey,
        text: 'old failure',
        timestamp: DateTime.now().subtract(const Duration(days: 9)),
        isOutgoing: true,
        messageId: 'old',
        status: MessageStatus.failed,
      );
      final delivered = other.copyWith(status: MessageStatus.delivered);

      final out = connector.resolveStaleIntroHoldsForTest([other, delivered]);

      expect(out[0].status, MessageStatus.failed);
      expect(out[1].status, MessageStatus.delivered);
    });

    test('it is idempotent, because it runs on every load', () {
      final once = connector.resolveStaleIntroHoldsForTest([
        held(const Duration(hours: 30)),
      ]);
      final twice = connector.resolveStaleIntroHoldsForTest(once);
      expect(twice.single.status, MessageStatus.notAccepted);
    });
  });

  group('the message states are append-only, because the index persists', () {
    test('both new values are last', () {
      expect(MessageStatus.values[4], MessageStatus.awaitingAcceptance);
      expect(MessageStatus.values[5], MessageStatus.notAccepted);
    });
  });
}
