// #1383, epic #1267: the awaiting-acceptance message state.
//
// Firmware #2327 lets a sender introduce itself to a node that does not hold
// its key. The recipient HOLDS the message until a person accepts it, and the
// ACK comes back only then. The retry budget covers about 90 seconds (3
// attempts at a 12.5 s floor, then a 30 s late-ACK grace), so without a state
// of its own an introduced DM is reported failed and later delivered: the
// defect #1223 and #316 closed.
//
// The owner ruled option B: a new client state, gated on Offband firmware,
// with non-Offband unchanged.

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/offband_dm_intro.dart';
import 'package:meshcore_open/models/contact.dart';
import 'package:meshcore_open/models/message.dart';
import 'package:meshcore_open/services/message_retry_service.dart';

final Uint8List _recipientKey = Uint8List.fromList(
  List<int>.generate(32, (i) => i + 1),
);

Contact _contact() => Contact(
  publicKey: _recipientKey,
  receivedName: 'Unproven',
  type: 1,
  pathLength: -1,
  path: Uint8List(0),
  lastSeen: DateTime.now(),
);

/// Drives one send to the point where the radio has confirmed it, which is
/// where a held introduction would be reported.
///
/// `sends` records what actually reached the transport, which is the only
/// honest way to assert a later message went out: a new message is announced
/// through `addMessage`, not `updateMessage`, so watching updates alone would
/// pass whether or not it was ever sent.
Future<({MessageRetryService svc, List<Message> updates, List<String> sends})>
_sent() async {
  final svc = MessageRetryService()..setMinAckWindowForTest(1);
  final updates = <Message>[];
  final sends = <String>[];
  svc.initialize(
    RetryServiceConfig(
      sendMessage: (_, text, _, _) async => sends.add(text),
      addMessage: (_, _) {},
      updateMessage: updates.add,
      clearContactPath: (_) {},
    ),
  );
  await svc.sendMessageWithRetry(contact: _contact(), text: 'hi');
  await Future<void>.delayed(const Duration(milliseconds: 20));
  svc.updateMessageFromSent(0x1234, 1);
  return (svc: svc, updates: updates, sends: sends);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the state exists and is append-only on the wire to disk', () {
    test('the new values are last, because status.index is persisted', () {
      // message_store.dart writes `status.index` and reads it back as
      // `MessageStatus.values[i]`. Inserting anywhere but the end silently
      // reinterprets every stored message, so the order is load-bearing.
      expect(MessageStatus.values[0], MessageStatus.pending);
      expect(MessageStatus.values[1], MessageStatus.sent);
      expect(MessageStatus.values[2], MessageStatus.delivered);
      expect(MessageStatus.values[3], MessageStatus.failed);
      expect(MessageStatus.values[4], MessageStatus.awaitingAcceptance);
      expect(MessageStatus.values[5], MessageStatus.notAccepted);
    });
  });

  group('a held introduction is not retried and not failed', () {
    test(
      'marking it stops the retry machinery and reports the state',
      () async {
        final h = await _sent();
        final id = h.updates.last.messageId;

        expect(h.svc.markAwaitingAcceptance(id), isTrue);
        expect(
          h.updates.last.status,
          MessageStatus.awaitingAcceptance,
          reason: 'the state has to reach the UI, not just the service',
        );

        // Well past the 1 ms ACK window this test armed. Before #1383 the
        // timeout would have retried and then failed it.
        await Future<void>.delayed(const Duration(milliseconds: 300));
        expect(
          h.updates.last.status,
          MessageStatus.awaitingAcceptance,
          reason:
              'a human acceptance is not a 90-second event; the timeout must '
              'neither retry nor fail a held message',
        );
        expect(
          h.updates.where((m) => m.status == MessageStatus.failed),
          isEmpty,
        );

        h.svc.dispose();
      },
    );

    test('it frees the per-contact queue, because one message is in flight '
        'per contact and a day-long hold would block every later DM', () async {
      final h = await _sent();
      final id = h.updates.last.messageId;
      h.svc.markAwaitingAcceptance(id);

      await h.svc.sendMessageWithRetry(contact: _contact(), text: 'second');
      await Future<void>.delayed(const Duration(milliseconds: 40));

      expect(
        h.sends,
        contains('second'),
        reason: 'the next DM to this contact must not wait on the hold',
      );

      h.svc.dispose();
    });

    test(
      'a message that already resolved is not moved into the state',
      () async {
        final h = await _sent();
        final id = h.updates.last.messageId;
        h.svc.handleAckReceived(0x1234, 100);
        expect(h.svc.markAwaitingAcceptance(id), isFalse);
        h.svc.dispose();
      },
    );

    test('an unknown message id is refused rather than invented', () async {
      final h = await _sent();
      expect(h.svc.markAwaitingAcceptance('no-such-message'), isFalse);
      h.svc.dispose();
    });
  });

  group('the state is self-limiting, so it cannot become a permanent lie', () {
    test('the bound is a day and is a client policy, not a protocol value', () {
      expect(
        MessageRetryService.maxAwaitingAcceptance,
        const Duration(hours: 24),
      );
    });

    test(
      'past the bound it resolves itself with no signal from the radio',
      () async {
        // The firmware hold queue is 4 deep and refuses the newest when full,
        // and its dm.intro setting can be off, so a hold that ends with no
        // signal back is a live case. The client resolves on what it can see.
        final h = await _sent();
        final id = h.updates.last.messageId;
        h.svc.markAwaitingAcceptance(id);

        h.svc.resolveNotAccepted(id);

        expect(
          h.updates.last.status,
          MessageStatus.notAccepted,
          reason: 'not delivered, not failed, and claiming no reason',
        );
        h.svc.dispose();
      },
    );

    // What actually protects this is `_cleanupMessage` on the ack path, which
    // takes the message out of `_pendingMessages`; the status guard inside
    // `resolveNotAccepted` is belt and braces. Proven by removing the guard,
    // after which this still passed. It asserts the user-visible outcome, not
    // the guard.
    test('an acceptance that arrives first wins over the bound', () async {
      final h = await _sent();
      final id = h.updates.last.messageId;
      h.svc.markAwaitingAcceptance(id);

      h.svc.handleAckReceived(0x1234, 5000);
      expect(h.updates.last.status, MessageStatus.delivered);

      // The bound firing afterwards must not overwrite a delivered message.
      h.svc.resolveNotAccepted(id);
      expect(
        h.updates.last.status,
        MessageStatus.delivered,
        reason: 'the bound only resolves a message that is still waiting',
      );
      h.svc.dispose();
    });

    test(
      'an acceptance long after the 15-minute ack sweep still resolves it',
      () async {
        // handleAckReceived sweeps ack-hash mappings older than 15 minutes,
        // and an acceptance is a human event routinely later than that. No
        // exemption turned out to be needed: the fallback scan over
        // `_expectedAckHashes` is not swept and matches the late accept on its
        // own. An exemption was written, then removed from the sweep, and this
        // test still passed, so it came out rather than staying in as
        // redundant code with a comment overstating its necessity.
        final h = await _sent();
        final id = h.updates.last.messageId;
        h.svc.markAwaitingAcceptance(id);

        // A sweep runs on every ack; an unrelated hash triggers one.
        h.svc.handleAckReceived(0xDEADBEEF, 10);
        h.svc.handleAckReceived(0x1234, 900000);

        expect(
          h.updates.last.status,
          MessageStatus.delivered,
          reason: 'the hold must survive the ordinary-send sweep window',
        );
        h.svc.dispose();
      },
    );
  });

  // #1389: the radio's own report of a revoked hold, and the ack-hash lookup
  // both reports are correlated through.
  group('correlation by the ack hash the radio quotes', () {
    test('it finds the message the confirmed hash belongs to', () async {
      final h = await _sent();
      final id = h.updates.last.messageId;
      expect(h.svc.pendingMessageIdForAckHash(0x1234), id);
      h.svc.dispose();
    });

    test('a hash nothing in flight expects finds nothing', () async {
      final h = await _sent();
      expect(h.svc.pendingMessageIdForAckHash(0xDEADBEEF), isNull);
      h.svc.dispose();
    });

    test('it still finds a HELD message, which is the whole point', () async {
      // `markAwaitingAcceptance` deliberately marks the message resolved to
      // free the per-contact queue. If that counted as "no longer findable",
      // the 0x21 revoke that follows would match nothing and the message
      // would sit claiming to be waiting until the 24-hour bound expired --
      // #1223 with its sign flipped, which is what #1389 exists to prevent.
      final h = await _sent();
      final id = h.updates.last.messageId;
      h.svc.markAwaitingAcceptance(id);

      expect(h.svc.pendingMessageIdForAckHash(0x1234), id);
      h.svc.dispose();
    });

    test('the lookup does not consume the mapping the accept needs', () async {
      final h = await _sent();
      final id = h.updates.last.messageId;
      h.svc.markAwaitingAcceptance(id);

      h.svc.pendingMessageIdForAckHash(0x1234);
      h.svc.pendingMessageIdForAckHash(0x1234);
      h.svc.handleAckReceived(0x1234, 5000);

      expect(
        h.updates.last.status,
        MessageStatus.delivered,
        reason: 'a destructive lookup would lose the acceptance',
      );
      h.svc.dispose();
    });

    test('a finished message is not found by its old hash', () async {
      final h = await _sent();
      h.svc.handleAckReceived(0x1234, 100);
      expect(h.svc.pendingMessageIdForAckHash(0x1234), isNull);
      h.svc.dispose();
    });
  });

  group("a revoked hold carries the radio's reason", () {
    test('the reason reaches the message', () async {
      final h = await _sent();
      final id = h.updates.last.messageId;
      h.svc.markAwaitingAcceptance(id);

      h.svc.resolveNotAccepted(id, reason: IntroRevokedReason.declined);

      expect(h.updates.last.status, MessageStatus.notAccepted);
      expect(h.updates.last.introRevokedReason, IntroRevokedReason.declined);
      h.svc.dispose();
    });

    test('the bound leaves the reason null, and that is not the same as '
        'a reason of "expired"', () async {
      // Only the radio can say a hold expired. The client timing out knows
      // nothing about why, and must not borrow the word.
      final h = await _sent();
      final id = h.updates.last.messageId;
      h.svc.markAwaitingAcceptance(id);

      h.svc.resolveNotAccepted(id);

      expect(h.updates.last.status, MessageStatus.notAccepted);
      expect(h.updates.last.introRevokedReason, isNull);
      h.svc.dispose();
    });

    test('a revoke for a message still in `sent` resolves it too', () async {
      // The 0x20 held report can be lost -- a dropped frame, or a reconnect
      // between the two frames. Refusing the revoke then would put the
      // message back on the retry path to report a bare failure, when the
      // radio has just said precisely why it was not delivered.
      final h = await _sent();
      final id = h.updates.last.messageId;
      expect(h.updates.last.status, MessageStatus.sent);

      h.svc.resolveNotAccepted(id, reason: IntroRevokedReason.blocked);

      expect(h.updates.last.status, MessageStatus.notAccepted);
      expect(h.updates.last.introRevokedReason, IntroRevokedReason.blocked);
      h.svc.dispose();
    });

    test('a revoked send does not block the contact', () async {
      // What makes this pass is `_cleanupMessage`: the queue gate resolves
      // active ids through `_pendingContacts`, so removing that entry opens
      // it. Verified by deleting the explicit `_onMessageResolved` call, after
      // which this still passed. It asserts the user-visible outcome -- the
      // next DM to this contact goes out -- not the mechanism.
      final h = await _sent();
      final id = h.updates.last.messageId;
      h.svc.resolveNotAccepted(id, reason: IntroRevokedReason.queueFull);

      await h.svc.sendMessageWithRetry(contact: _contact(), text: 'second');
      await Future<void>.delayed(const Duration(milliseconds: 40));

      expect(
        h.sends,
        contains('second'),
        reason: 'a revoked send must not block the contact forever',
      );
      h.svc.dispose();
    });

    test('a delivered message is never overwritten by a late revoke', () async {
      final h = await _sent();
      final id = h.updates.last.messageId;
      h.svc.handleAckReceived(0x1234, 100);
      expect(h.updates.last.status, MessageStatus.delivered);

      h.svc.resolveNotAccepted(id, reason: IntroRevokedReason.expired);

      expect(h.updates.last.status, MessageStatus.delivered);
      h.svc.dispose();
    });

    test('a resend clears the old reason with the old status', () async {
      // The reason describes a hold that has ended. Carrying it onto a fresh
      // attempt would caption a pending message with a stale refusal.
      final h = await _sent();
      final id = h.updates.last.messageId;
      h.svc.markAwaitingAcceptance(id);
      h.svc.resolveNotAccepted(id, reason: IntroRevokedReason.declined);

      final resent = h.updates.last.copyWith(status: MessageStatus.pending);
      expect(resent.introRevokedReason, isNull);
      h.svc.dispose();
    });
  });
}
