// #1389, found by the adversarial review on 2026-12-06: the read-time
// resolution of a stale held introduction was correct on screen and wrong
// everywhere else.
//
// Two gaps, both real, both in the same place:
//
//   1. The mapping never wrote the resolution down, so the STORE kept saying
//      `awaitingAcceptance` indefinitely. The honest status existed only in
//      memory, and only because the sweep happened to run again.
//   2. `_loadedConversationKeys` makes that sweep run once per contact per
//      SESSION. A message loaded at hour 23 of its hold -- with no live retry
//      timer, because the process that sent it is gone -- was never resolved
//      at all while the session lasted. The owner's sessions run for days.
//
// The review also claimed the conversation list would show "waiting" forever.
// That part is wrong: `contacts_screen.dart` renders no `MessageStatus` at
// all, so there is no preview path to go stale. Checked before fixing.

import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/models/message.dart';
import 'package:meshcore_open/services/message_retry_service.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/message_store.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Wait until [ready] holds, up to [deadline], checking often.
///
/// For asserting on something a `Timer` and an unawaited save produce. A fixed
/// sleep long enough for a loaded CI runner is a slow test for everyone, and a
/// short one is a flake; this is fast when the machine is fast and patient
/// when it is not.
Future<void> _until(
  bool Function() ready, {
  Duration deadline = const Duration(seconds: 5),
}) async {
  final giveUpAt = DateTime.now().add(deadline);
  while (!ready() && DateTime.now().isBefore(giveUpAt)) {
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late OffbandDatabase db;
  late MeshCoreConnector connector;
  late MessageStore store;

  final contactKey = 'cc' * 32;
  final selfKey = Uint8List.fromList(List<int>.filled(32, 0xAA));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    db = OffbandDatabase(NativeDatabase.memory());
    BlobStore.overrideForTest(BlobStore(db));

    connector = MeshCoreConnector();
    connector.setSelfPublicKeyForTest(selfKey);
    connector.wireMessageStoreForTest();
    connector.setConnectedForTest();

    store = MessageStore()..setPublicKeyHex = connector.selfPublicKeyHex;
  });

  tearDown(() async {
    MessageRetryService.resetAwaitingAcceptanceBoundForTest();
    connector.dispose();
    // The sweep's save is deliberately not awaited by the load path, so let it
    // land before the database goes. Without this the next test fails on a
    // closed database, which says nothing about the code under test.
    await Future<void>.delayed(const Duration(milliseconds: 80));
    BlobStore.clearTestOverride();
    await db.close();
  });

  Message held(Duration age, {String id = 'm1'}) => Message(
    senderKey: Uint8List.fromList(List<int>.filled(32, 0xCC)),
    text: 'hi',
    timestamp: DateTime.now().subtract(age),
    isOutgoing: true,
    messageId: id,
    status: MessageStatus.awaitingAcceptance,
    sentAt: DateTime.now().subtract(age),
  );

  group('the resolution is written down, not only shown', () {
    test('a hold past the bound is saved as not accepted', () async {
      final out = connector.applyIntroHoldSweepForTest(contactKey, [
        held(const Duration(hours: 25)),
      ]);
      expect(out.single.status, MessageStatus.notAccepted);

      // The point of the test: disk, not the returned list.
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final stored = await store.loadMessages(contactKey);
      expect(stored.single.status, MessageStatus.notAccepted);
      expect(stored.single.introRevokedReason, isNull);
    });

    test('nothing is written when nothing changed', () async {
      // A save on every conversation load would be a write per contact per
      // open, for no reason.
      await store.saveMessages(contactKey, [
        held(const Duration(hours: 1), id: 'keepme'),
      ]);
      final before = await store.loadMessages(contactKey);
      expect(before.single.status, MessageStatus.awaitingAcceptance);

      connector.applyIntroHoldSweepForTest(contactKey, before);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final after = await store.loadMessages(contactKey);
      expect(after.single.status, MessageStatus.awaitingAcceptance);
    });
  });

  group('a hold that crosses the bound mid-session resolves itself', () {
    test('a timer firing on the boundary still resolves its message', () async {
      // Why this test is not the polling one below: the handler used to ask
      // DateTime.now() whether the bound had elapsed, and it resolves only on
      // `now >= at + bound`. A timer measures elapsed time while
      // DateTime.now() is a coarse wall clock, so a timer firing a tick early
      // by that clock was told it was still inside the bound -- and it had
      // already dropped itself from the map, leaving the message claiming to
      // be waiting for acceptance for the rest of the session (#1416).
      //
      // Deterministic because it names the boundary instead of racing to it:
      // the deadline is in the future by the wall clock, which is exactly the
      // early-fire case, and no timer is involved at all. The polling test
      // below could only ever hit this by luck, which is what it did -- two
      // failures in five isolated runs.
      MessageRetryService.setAwaitingAcceptanceBoundForTest(
        const Duration(seconds: 30),
      );
      final message = held(Duration.zero, id: 'on-the-boundary');
      final loaded = connector.applyIntroHoldSweepForTest(contactKey, [
        message,
      ]);
      expect(
        loaded.single.status,
        MessageStatus.awaitingAcceptance,
        reason: 'inside a 30 s bound on load',
      );
      connector.seedConversationForTest(contactKey, loaded);

      final at = message.sentAt ?? message.timestamp;
      connector.introHoldDeadlineForTest(
        contactKey,
        message.messageId,
        at.add(MessageRetryService.awaitingAcceptanceBound),
      );

      expect(
        connector.conversationForTest(contactKey).single.status,
        MessageStatus.notAccepted,
        reason: 'the timer fired because the bound elapsed, so it elapsed',
      );
      expect(connector.introHoldTimerCountForTest, 0);
    });

    test('it resolves without a second conversation load', () async {
      // The gap: the sweep runs once per contact per session, so without a
      // timer this message would still claim to be waiting when the bound
      // passed, for however long the session lasts.
      // Two seconds, not 120 ms. The sweep reads the clock twice (once to map
      // statuses, once to size the timer), and a 120 ms bound let a loaded
      // runner land those two reads either side of it: the mapping said "still
      // held", the arming said "already expired", and nothing resolved the
      // message at all. Wide enough that the straddle needs a two-second
      // pause, and the production side now arms at zero rather than skipping.
      MessageRetryService.setAwaitingAcceptanceBoundForTest(
        const Duration(seconds: 2),
      );

      // Its own id. The retry service keys resolution state by message id and
      // outlives a single test, so reusing the shared default 'm1' let an
      // earlier test's resolution of 'm1' refuse this one's.
      final message = held(Duration.zero, id: 'mid-session');
      final loaded = connector.applyIntroHoldSweepForTest(contactKey, [
        message,
      ]);
      expect(
        loaded.single.status,
        MessageStatus.awaitingAcceptance,
        reason: 'inside the bound on load, so it is left alone',
      );
      connector.seedConversationForTest(contactKey, loaded);

      // Poll to a generous deadline rather than sleeping a fixed 300 ms. The
      // first version slept once and passed on a developer machine while
      // failing on a loaded CI runner, where a 120 ms timer and the save it
      // triggers do not land inside 300 ms (meshcore-client#1400 CI, run
      // 48008541474). The assertion is unchanged; only the patience is. A
      // broken mechanism still fails here, it just takes up to 5 s to say so.
      await _until(
        () =>
            connector.conversationForTest(contactKey).single.status ==
            MessageStatus.notAccepted,
      );

      expect(
        connector.conversationForTest(contactKey).single.status,
        MessageStatus.notAccepted,
      );

      // Waits for the write rather than assuming it already landed. The
      // handler saves without awaiting, so the in-memory status flipping above
      // says nothing about the store: this read used to race a write still in
      // flight, and lost often enough to fail CI on unrelated branches. The
      // claim is unchanged -- the resolution reaches disk -- and a mechanism
      // that never writes still fails here, it just takes the deadline to say
      // so.
      // Empty is one of the states this waits out, and the one that made the
      // old read fail as `Bad state: No element` rather than as a status: the
      // save had not only not landed, it had not started.
      var stored = await store.loadMessages(contactKey);
      final giveUpAt = DateTime.now().add(const Duration(seconds: 5));
      while (DateTime.now().isBefore(giveUpAt) &&
          stored.firstOrNull?.status != MessageStatus.notAccepted) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        stored = await store.loadMessages(contactKey);
      }
      expect(stored.single.status, MessageStatus.notAccepted);
    });

    test('every message left held comes out of a sweep with a timer', () async {
      // The invariant the flake broke: a message the sweep leaves
      // `awaitingAcceptance` must have something that will resolve it. The old
      // code could leave one with neither, when its two clock reads landed
      // either side of the bound. One read now, so the two agree by
      // construction.
      //
      // Honest about its reach: this passes against the old code too, because
      // the race needed a pause between two adjacent statements. It is the
      // contract, not a reproduction.
      MessageRetryService.setAwaitingAcceptanceBoundForTest(
        const Duration(seconds: 30),
      );

      // Distinct ids: the timer map is keyed by message id, so three copies of
      // the default 'm1' would be one held message wearing three hats.
      final swept = connector.applyIntroHoldSweepForTest(contactKey, [
        held(Duration.zero, id: 'a'),
        held(const Duration(seconds: 10), id: 'b'),
        held(const Duration(seconds: 29), id: 'c'),
      ]);

      final stillHeld = swept
          .where((m) => m.status == MessageStatus.awaitingAcceptance)
          .length;
      expect(stillHeld, 3, reason: 'all three are inside a 30 s bound');
      expect(connector.introHoldTimerCountForTest, stillHeld);
    });

    test('no timer is armed for a message already past the bound', () async {
      // It was resolved by the mapping, so a timer would fire against a
      // finished message. One timer per held message, and only while held.
      MessageRetryService.setAwaitingAcceptanceBoundForTest(
        const Duration(milliseconds: 60),
      );
      final out = connector.applyIntroHoldSweepForTest(contactKey, [
        held(const Duration(hours: 25)),
      ]);
      expect(out.single.status, MessageStatus.notAccepted);
      expect(connector.introHoldTimerCountForTest, 0);
    });

    test('a second load does not arm a second timer for the same message', () {
      MessageRetryService.setAwaitingAcceptanceBoundForTest(
        const Duration(seconds: 30),
      );
      final messages = [held(Duration.zero)];
      connector.applyIntroHoldSweepForTest(contactKey, messages);
      connector.applyIntroHoldSweepForTest(contactKey, messages);
      expect(connector.introHoldTimerCountForTest, 1);
    });

    test('the timers die with the connector, not with the connection', () {
      // A hold waits on a person, not on the link, so a disconnect must not
      // cancel it. Only the process ending does.
      //
      // Its own connector, because this one is disposed inside the test and
      // the shared tearDown would dispose it a second time.
      MessageRetryService.setAwaitingAcceptanceBoundForTest(
        const Duration(seconds: 30),
      );
      final own = MeshCoreConnector();
      own.setSelfPublicKeyForTest(selfKey);
      own.wireMessageStoreForTest();
      own.setConnectedForTest();

      own.applyIntroHoldSweepForTest(contactKey, [held(Duration.zero)]);
      expect(own.introHoldTimerCountForTest, 1);

      own.dispose();
      expect(own.introHoldTimerCountForTest, 0);
    });
  });

  group('the bound itself', () {
    test('the shipped policy is a day, whatever a test sets', () {
      MessageRetryService.setAwaitingAcceptanceBoundForTest(
        const Duration(seconds: 1),
      );
      expect(
        MessageRetryService.maxAwaitingAcceptance,
        const Duration(hours: 24),
        reason: 'the const is the policy; only the override moves',
      );
      MessageRetryService.resetAwaitingAcceptanceBoundForTest();
      expect(
        MessageRetryService.awaitingAcceptanceBound,
        const Duration(hours: 24),
      );
    });
  });
}
