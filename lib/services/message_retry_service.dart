import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:crypto/crypto.dart';
import '../connector/offband_dm_intro.dart';
import '../models/contact.dart';
import '../models/message.dart';
import '../models/path_selection.dart';
import 'app_settings_service.dart';
import 'app_debug_log_service.dart';

class _AckHistoryEntry {
  final String messageId;
  final List<int> ackHashes;
  final DateTime timestamp;

  _AckHistoryEntry({
    required this.messageId,
    required this.ackHashes,
    required this.timestamp,
  });
}

/// (messageId, timestamp, attemptIndex, pathSelection), stored per ACK hash
/// for O(1) lookup.  [pathSelection] snapshots the route used for this
/// specific attempt so that a late PUSH_CODE_SEND_CONFIRMED credits the
/// correct path even when the message has since been retried on a different
/// route.
typedef AckHashMapping = ({
  String messageId,
  DateTime timestamp,
  int attemptIndex,
  PathSelection? pathSelection,
});

class RetryServiceConfig {
  final Future<void> Function(Contact, String, int, int) sendMessage;
  final void Function(String, Message) addMessage;
  final void Function(Message) updateMessage;
  final Function(Contact)? clearContactPath;

  /// Carries `hashWidth` because a route's bytes are meaningless without the
  /// width they were captured at: a 2-byte route written at width 1 reads as
  /// twice as many 1-byte hops and routes to the wrong nodes (#279).
  final Function(Contact, Uint8List, int, {int hashWidth})? setContactPath;
  final int Function(int pathLength, int messageBytes, {String? contactKey})?
  calculateTimeout;
  final Uint8List? Function()? getSelfPublicKey;
  final String Function(Contact, String)? prepareContactOutboundText;
  final AppSettingsService? appSettingsService;
  final AppDebugLogService? debugLogService;
  final void Function(String, PathSelection, bool, int?)? recordPathResult;
  final void Function(String, int, int, int)? onDeliveryObserved;
  final PathSelection? Function(
    String contactKey,
    int attemptIndex,
    int maxRetries,
    List<PathSelection> recentSelections,
  )?
  selectRetryPath;

  const RetryServiceConfig({
    required this.sendMessage,
    required this.addMessage,
    required this.updateMessage,
    this.clearContactPath,
    this.setContactPath,
    this.calculateTimeout,
    this.getSelfPublicKey,
    this.prepareContactOutboundText,
    this.appSettingsService,
    this.debugLogService,
    this.recordPathResult,
    this.onDeliveryObserved,
    this.selectRetryPath,
  });
}

class MessageRetryService extends ChangeNotifier {
  /// Never wait less than this for a DM's ACK, whatever the formula says.
  ///
  /// Measured, not chosen. Upload OB-ZRNBY (2026-11-27) carries 24 completed
  /// round trips as reported by the radio in `PUSH_CODE_SEND_CONFIRMED`: median
  /// 6771 ms, 90th percentile 12394 ms, against windows this code armed with a
  /// median of 4884 ms. Over half of all ACKs were arriving after the attempt
  /// that earned them had already timed out, and 83 DMs cost 311
  /// transmissions. The owner ruled the 90th percentile, rounded up.
  ///
  /// `calculateTimeout` derives a window from airtime, which is the wrong
  /// dominant term: on a multi-hop mesh the time goes into repeater forwarding
  /// delay and `TXT_ACK_DELAY`, not onto the air, so an airtime-derived value
  /// under-predicts and no coefficient fixes that. This floor is the measured
  /// reality; the formula still governs anything slower.
  ///
  /// The floor lives here, not in `calculateTimeout`, because that method also
  /// feeds the repeater CLI budget, where a floor added 11.5 s to every command
  /// (#530/#533).
  ///
  /// Those 24 samples exist only for messages that were eventually confirmed,
  /// so they are conditioned on success: the true 90th percentile is higher
  /// than 12394 ms, not lower. This is a lower bound. (#316)
  static const int minAckWindowMs = 12500;

  /// Ceiling on a single attempt's ACK window.
  ///
  /// `timeoutMs` reaches [updateMessageFromSent] as a raw `readUInt32LE` off
  /// the RESP_CODE_SENT frame, with nothing bounding it. While the local
  /// computation overwrote that value this did not matter; now that the radio's
  /// estimate is a floor, a garbage frame could arm a timer days long. One
  /// message in flight per contact is a queue invariant, so that would wedge
  /// every later DM to that contact until the app restarted.
  ///
  /// 60 s is about four times the longest real round trip in the OB-ZRNBY
  /// capture (16266 ms), so it cannot clip a legitimate wait. (#316)
  static const int maxAckWindowMs = 60000;

  int _minAckWindowMs = minAckWindowMs;

  /// The path last written to the radio for a message, by message id.
  ///
  /// A hand-picked route is pushed once per send, but "once" cannot mean "only
  /// on attempt 0": the user can change the override between attempts, and
  /// `updatePendingContact` hands the new one to the retry in flight. Keyed on
  /// the route itself so a change is written and an unchanged pin is not,
  /// which is what keeps this from becoming the per-attempt re-assert that
  /// #1198 removed. (#1223)
  final Map<String, String> _lastPushedPath = {};

  /// Lowers the ACK floor so a test can drive a retry without a 12.5 s
  /// wall-clock wait per attempt. Production never calls this.
  @visibleForTesting
  void setMinAckWindowForTest(int ms) => _minAckWindowMs = ms;

  static const int maxAckHistorySize = 100;
  // How long to wait for the radio's RESP_CODE_SENT before treating an
  // apparently-sent message as failed so it can't wedge the queue (#395).
  static const int _sentConfirmationTimeoutMs = 8000;
  // Three attempts, not five. With the ACK window raised to the measured 90th
  // percentile, five attempts spent the same total wait on transmissions that
  // mostly fired before an answer could arrive: 83 DMs cost 311 of them in
  // OB-ZRNBY. Three attempts at the wider window give up after about the same
  // elapsed time as five at the old one, while putting roughly 40% less traffic
  // on a shared mesh. It also keeps every attempt's ACK hash distinct, since
  // the firmware masks `attempt & 3` and attempt 4 collided with attempt 0.
  // (#316)
  int _maxRetries = 3;
  int get maxRetries => _maxRetries;

  final Map<String, Timer> _timeoutTimers = {};
  final Map<String, Timer> _sentConfirmationTimers = {};
  final Map<String, Message> _pendingMessages = {};
  final Map<String, Contact> _pendingContacts = {};
  final Map<String, List<PathSelection>> _attemptPathHistory = {};
  final Map<String, AckHashMapping> _ackHashToMessageId = {};
  final Map<String, List<int>> _expectedAckHashes = {};
  final List<_AckHistoryEntry> _ackHistory = [];
  final Map<String, List<String>> _sendQueue = {};
  final Set<String> _activeMessages = {};
  final Set<String> _resolvedMessages = {};
  final Map<String, String> _expectedHashToMessageId = {};

  RetryServiceConfig? _config;

  MessageRetryService();

  void initialize(RetryServiceConfig config) {
    _config = config;
  }

  void setMaxRetries(int value) {
    _maxRetries = value.clamp(2, 10);
  }

  /// Compute expected ACK hash using same algorithm as firmware:
  /// SHA256([timestamp(4)][attempt(1)][text][sender_pubkey(32)]) -> first 4 bytes
  static int computeExpectedAckHash(
    int timestampSeconds,
    int attempt,
    String text,
    Uint8List senderPubKey,
  ) {
    final textBytes = utf8.encode(text);
    final buffer = Uint8List(4 + 1 + textBytes.length + senderPubKey.length);
    int offset = 0;

    // timestamp (4 bytes, little-endian)
    buffer[offset++] = timestampSeconds & 0xFF;
    buffer[offset++] = (timestampSeconds >> 8) & 0xFF;
    buffer[offset++] = (timestampSeconds >> 16) & 0xFF;
    buffer[offset++] = (timestampSeconds >> 24) & 0xFF;

    // attempt (1 byte)
    buffer[offset++] = attempt & 0x03;

    // text
    buffer.setRange(offset, offset + textBytes.length, textBytes);
    offset += textBytes.length;

    // sender public key (32 bytes)
    buffer.setRange(offset, offset + senderPubKey.length, senderPubKey);

    // Compute SHA256 and return first 4 bytes
    final hash = sha256.convert(buffer);
    final bytes = Uint8List.fromList(hash.bytes.sublist(0, 4));
    return (bytes[3] << 24) | (bytes[2] << 16) | (bytes[1] << 8) | bytes[0];
  }

  Future<void> sendMessageWithRetry({
    required Contact contact,
    required String text,
    String? originalText,
    String? translatedLanguageCode,
    String? translationModelId,
    Uint8List? pathBytes,
    int? pathLength,
  }) async {
    final messageId = const Uuid().v4();
    final resolved = resolvePathSelection(contact);
    final messagePathBytes =
        pathBytes ?? Uint8List.fromList(resolved.pathBytes);
    final messagePathLength =
        pathLength ?? (resolved.useFlood ? -1 : resolved.hopCount);
    final message = Message(
      senderKey: contact.publicKey,
      text: text,
      originalText: originalText,
      translatedLanguageCode: translatedLanguageCode,
      translationModelId: translationModelId,
      timestamp: DateTime.now(),
      isOutgoing: true,
      status: MessageStatus.pending,
      messageId: messageId,
      retryCount: 0,
      pathLength: messagePathLength,
      pathBytes: messagePathBytes,
    );

    _pendingMessages[messageId] = message;
    _pendingContacts[messageId] = contact;

    _config?.addMessage(contact.publicKeyHex, message);

    // Queue per contact, only one message in-flight at a time to avoid
    // overflowing the firmware's 8-entry expected_ack_table.
    final contactKey = contact.publicKeyHex;
    _sendQueue[contactKey] ??= [];
    _sendQueue[contactKey]!.add(messageId);

    if (!_activeMessages.any(
      (id) => _pendingContacts[id]?.publicKeyHex == contactKey,
    )) {
      _sendNextForContact(contactKey);
    }
  }

  void _sendNextForContact(String contactKey) {
    final queue = _sendQueue[contactKey];
    if (queue == null) return;

    // Drain stale entries iteratively instead of recursing.
    while (queue.isNotEmpty) {
      final messageId = queue.removeAt(0);
      if (_pendingMessages.containsKey(messageId)) {
        _activeMessages.add(messageId);
        _attemptSend(messageId).catchError((e) {
          debugPrint('_attemptSend threw for $messageId: $e');
          final msg = _pendingMessages[messageId];
          if (msg != null) {
            final failed = msg.copyWith(status: MessageStatus.failed);
            _pendingMessages[messageId] = failed;
            _config?.updateMessage(failed);
          }
          // This path does not run _cleanupMessage, because the other pending
          // maps still have to be reachable for a late ACK from an earlier
          // attempt. `_lastPushedPath` only records what we last told the
          // radio and ACK matching never reads it, so it is dropped here
          // rather than left to accumulate. (#1223, review round 2)
          _lastPushedPath.remove(messageId);
          _onMessageResolved(messageId, contactKey);
        });
        return;
      }
    }
  }

  void _onMessageResolved(String messageId, String contactKey) {
    if (_resolvedMessages.contains(messageId)) return;
    _resolvedMessages.add(messageId);
    _activeMessages.remove(messageId);
    _sendNextForContact(contactKey);
  }

  static const PathSelection _floodSelection = PathSelection(
    pathBytes: [],
    hopCount: -1,
    useFlood: true,
  );

  /// The path for this attempt, or null to let the contact's own resolution
  /// stand.
  ///
  /// The final attempt always floods. Clearing the stored path and flooding is
  /// the only recovery the wire protocol offers, because there is no per-send
  /// routing field: the radio routes a DM direct whenever it holds a path, and
  /// flood is how the mesh teaches it a new one. That makes the fallback part
  /// of sending a DM rather than a preference, so it is no longer behind
  /// `autoRouteRotationEnabled` (R1), and a path override no longer suppresses
  /// it (R4). An override still picks the route for every earlier attempt.
  /// (#1198/#1223)
  PathSelection? _selectPathForAttempt(Message message, Contact contact) {
    final config = _config;
    if (config == null) return null;

    final bool isFinalAttempt =
        maxRetries <= 0 || message.retryCount >= maxRetries - 1;

    // A zero-hop override is the retired "Direct" mode and is not an override
    // any more (#1223 R2), so it must not suppress path rotation either.
    final bool hasOverride =
        contact.pathOverride != null && contact.pathOverride != 0;

    if (hasOverride || config.selectRetryPath == null) {
      return isFinalAttempt ? _floodSelection : null;
    }

    final recentSelections = List<PathSelection>.from(
      _attemptPathHistory[message.messageId] ?? const <PathSelection>[],
    );
    return config.selectRetryPath!(
      contact.publicKeyHex,
      message.retryCount,
      maxRetries,
      recentSelections,
    );
  }

  void _recordAttemptPathHistory(String messageId, PathSelection selection) {
    if (selection.useFlood) return;
    final history = _attemptPathHistory.putIfAbsent(messageId, () => []);
    history.add(selection);
    if (history.length > recentAttemptDiversityWindow) {
      history.removeAt(0);
    }
  }

  Future<void> _attemptSend(String messageId) async {
    final message = _pendingMessages[messageId];
    final contact = _pendingContacts[messageId];
    final config = _config;

    if (message == null || contact == null || config == null) return;

    final currentSelection = _selectPathForAttempt(message, contact);

    if (currentSelection != null) {
      final updatedMessage = message.copyWith(
        pathLength: currentSelection.useFlood ? -1 : currentSelection.hopCount,
        pathBytes: currentSelection.useFlood
            ? Uint8List(0)
            : Uint8List.fromList(currentSelection.pathBytes),
      );
      _pendingMessages[messageId] = updatedMessage;
    } else if (message.retryCount > 0) {
      // No schedule entry for this retry, re-resolve path from current contact
      // state so user's path override changes are picked up between retries.
      final resolved = resolvePathSelection(contact);
      final updatedMessage = message.copyWith(
        pathLength: resolved.useFlood ? -1 : resolved.hopCount,
        pathBytes: Uint8List.fromList(resolved.pathBytes),
      );
      _pendingMessages[messageId] = updatedMessage;
    }

    // Re-read after potential schedule update
    final effectiveMessage = _pendingMessages[messageId] ?? message;

    // The radio owns the path. It learns one from a path-return and persists
    // it (firmware BaseChatMesh::onContactPathRecv, DataStore writes out_path),
    // so the client has no business writing a path back to it on a retry. The
    // path this send was created with is a snapshot: re-asserting it before
    // every attempt overwrote whatever the radio had, including a fresher
    // route it had just learned, and guaranteed the clear below never ran.
    //
    // Clearing is kept: it is a per-send routing decision the radio cannot
    // make for us, because the wire protocol has no per-send routing field.
    // Clearing a dead path is how the mesh re-learns one. (#1198/#1223)
    final bool useFlood = currentSelection != null
        ? currentSelection.useFlood
        : (effectiveMessage.pathLength != null &&
              effectiveMessage.pathLength! < 0);

    if (useFlood) {
      if (config.clearContactPath != null) {
        await config.clearContactPath!(contact);
      }
    } else if ((contact.pathOverride ?? 0) > 0) {
      // A route the user chose by hand, written when it is not already what we
      // told the radio.
      //
      // This is not the defect above. That was a client-side snapshot of a
      // path the RADIO had learned, re-asserted before every attempt, which
      // could overwrite a fresher route the radio had just picked up off the
      // air. This is the user's own explicit choice, and it has to be written
      // at all because the previous send's final attempt may have cleared it:
      // the fallback floods, and flooding means clearing the stored path.
      // Without it a pinned route stops being honoured after one bad send
      // while the UI still claims it, which is the silent failure that got
      // "Direct" removed. (#1223 R4)
      //
      // Keyed on the route rather than on `retryCount == 0`, because the user
      // can change the override between attempts and `updatePendingContact`
      // hands the new one to the retry in flight. Gating on attempt 0 left the
      // radio transmitting the old pin while this side had already re-armed
      // its timeout and its path-weight bookkeeping for the new one.
      final resolved = resolvePathSelection(contact);
      final signature =
          '${resolved.hopCount}:${resolved.hashWidth}:'
          '${resolved.pathBytes.join(",")}';
      if (config.setContactPath != null &&
          resolved.pathBytes.isNotEmpty &&
          _lastPushedPath[messageId] != signature) {
        await config.setContactPath!(
          contact,
          Uint8List.fromList(resolved.pathBytes),
          resolved.hopCount,
          hashWidth: resolved.hashWidth,
        );
        _lastPushedPath[messageId] = signature;
      }
    }

    // Re-validate after async gap, a timer or ACK could have resolved/retried
    // this message while we were awaiting the path callback.
    final currentMessage = _pendingMessages[messageId];
    if (currentMessage == null || _resolvedMessages.contains(messageId)) {
      debugPrint(
        '_attemptSend: message $messageId resolved during path sync, aborting',
      );
      return;
    }
    if (currentMessage.retryCount != message.retryCount) {
      debugPrint(
        '_attemptSend: message $messageId retryCount changed during path sync, aborting',
      );
      return;
    }

    if (currentSelection != null) {
      _recordAttemptPathHistory(messageId, currentSelection);
    }

    final attempt = message.retryCount;
    final timestampSeconds = message.timestamp.millisecondsSinceEpoch ~/ 1000;

    // Compute expected ACK hash that device will return in RESP_CODE_SENT
    // IMPORTANT: Use the transformed text (with SMAZ encoding if enabled) to match device's hash
    final selfPubKey = config.getSelfPublicKey?.call();
    if (selfPubKey != null) {
      final outboundText =
          config.prepareContactOutboundText?.call(contact, message.text) ??
          message.text;
      final expectedHash = MessageRetryService.computeExpectedAckHash(
        timestampSeconds,
        attempt,
        outboundText,
        selfPubKey,
      );
      final expectedHashHex = expectedHash.toRadixString(16).padLeft(8, '0');
      _expectedHashToMessageId[expectedHashHex] = messageId;

      final shortText = message.text.length > 20
          ? '${message.text.substring(0, 20)}...'
          : message.text;
      config.debugLogService?.info(
        'Sent "$shortText" to ${contact.name} → expect ACK hash $expectedHashHex (attempt $attempt)',
        tag: 'AckHash',
      );
    }

    // Await so a send failure (e.g. an oversized BLE write) propagates to the
    // catchError in _sendNextForContact, which marks the message failed and
    // drains the per-contact queue instead of wedging it (#395).
    await config.sendMessage(contact, message.text, attempt, timestampSeconds);

    // The write reached the transport; now guard the window until the radio
    // returns RESP_CODE_SENT. If it never does (frame dropped on the wire), this
    // message would otherwise stay "active" forever and block the queue (#395).
    _startSentConfirmationTimer(messageId);
  }

  void _startSentConfirmationTimer(String messageId) {
    _sentConfirmationTimers[messageId]?.cancel();
    _sentConfirmationTimers[messageId] = Timer(
      const Duration(milliseconds: _sentConfirmationTimeoutMs),
      () => _handleSentConfirmationTimeout(messageId),
    );
  }

  void _handleSentConfirmationTimeout(String messageId) {
    _sentConfirmationTimers.remove(messageId);
    final message = _pendingMessages[messageId];
    final contact = _pendingContacts[messageId];
    if (message == null || contact == null) return;
    // RESP_CODE_SENT would have moved the status to sent (and cancelled this
    // timer); still-pending here means the radio never confirmed the send.
    if (message.status != MessageStatus.pending) return;

    final failed = message.copyWith(status: MessageStatus.failed);
    _pendingMessages[messageId] = failed;
    _config?.updateMessage(failed);
    _config?.debugLogService?.warn(
      'No RESP_CODE_SENT within ${_sentConfirmationTimeoutMs}ms, marking send failed',
      tag: 'AckHash',
    );
    notifyListeners();
    _onMessageResolved(messageId, contact.publicKeyHex);
  }

  /// The radio answered a DM send with RESP_CODE_ERR instead of RESP_CODE_SENT,
  /// for example NOT_FOUND when it does not hold the contact. A retry cannot
  /// succeed, so the message fails now and keeps the reason. Matched only when
  /// exactly one send is waiting, as [_adoptUnpredictedSentHash] does. (#1028)
  bool failAwaitingSendOnRadioError(int errCode) {
    final awaiting = _sendsAwaitingConfirmation;
    if (awaiting.length != 1) {
      if (awaiting.isNotEmpty) {
        _config?.debugLogService?.warn(
          'Radio error $errCode with ${awaiting.length} sends waiting; '
          'cannot tell which it refused',
          tag: 'AckHash',
        );
      }
      return false;
    }
    final messageId = awaiting.first;
    final message = _pendingMessages[messageId];
    final contact = _pendingContacts[messageId];
    if (message == null || contact == null) return false;
    _sentConfirmationTimers.remove(messageId)?.cancel();
    _expectedHashToMessageId.removeWhere((_, id) => id == messageId);

    final failed = message.copyWith(
      status: MessageStatus.failed,
      radioErrorCode: errCode,
    );
    _pendingMessages[messageId] = failed;
    _config?.updateMessage(failed);
    _config?.debugLogService?.warn(
      'Radio refused the message to ${contact.name} (error $errCode), '
      'marking send failed',
      tag: 'AckHash',
    );
    notifyListeners();
    _onMessageResolved(messageId, contact.publicKeyHex);
    return true;
  }

  /// Message ids whose send reached the radio but whose RESP_CODE_SENT has not
  /// arrived yet.
  List<String> get _sendsAwaitingConfirmation => _sentConfirmationTimers.keys
      .where((id) => _pendingMessages[id]?.status == MessageStatus.pending)
      .toList();

  /// The radio is authoritative for the expected-ACK hash it reports in
  /// RESP_CODE_SENT. Firmware forks build the message payload differently, so
  /// the hash recomputed locally can disagree while the send itself is fine.
  /// When that happened the message stayed pending, the 8s watchdog from #395
  /// marked an already-delivered DM failed, and the genuine ACK later matched
  /// nothing because every downstream map is only populated on the match path.
  /// Captured on a Wadamesh radio in #449.
  ///
  /// This frame is the reply to our own CMD_SEND_TXT_MSG, so adopt the radio's
  /// value when exactly one send is awaiting confirmation. With zero or several
  /// candidates the correlation would be a guess, so keep the old behaviour.
  ///
  /// [allowed] is false when a channel message is also awaiting its
  /// RESP_CODE_SENT. Channel sends share this frame, so adopting there could
  /// attach a channel message's confirmation to an unrelated direct message.
  String? _adoptUnpredictedSentHash(
    String ackHashHex,
    RetryServiceConfig config, {
    required bool allowed,
  }) {
    if (!allowed) {
      config.debugLogService?.warn(
        'RESP_CODE_SENT: ACK hash $ackHashHex matches no pending message and a '
        'channel send is also awaiting confirmation, not adopting',
        tag: 'AckHash',
      );
      return null;
    }

    final awaiting = _sendsAwaitingConfirmation;
    if (awaiting.length != 1) {
      config.debugLogService?.warn(
        'RESP_CODE_SENT: ACK hash $ackHashHex matches no pending message and '
        '${awaiting.length} sends are awaiting confirmation, ignoring',
        tag: 'AckHash',
      );
      return null;
    }

    final messageId = awaiting.first;
    final message = _pendingMessages[messageId];
    final text = message?.text ?? '';
    final shortText = text.length > 20 ? '${text.substring(0, 20)}...' : text;
    config.debugLogService?.warn(
      'RESP_CODE_SENT: ACK hash $ackHashHex is not the hash we predicted, '
      'adopting the radio value for "$shortText" (the radio is authoritative, '
      'see #449)',
      tag: 'AckHash',
    );

    // Drop the stale prediction so it cannot mis-match a later reply.
    _expectedHashToMessageId.removeWhere((_, id) => id == messageId);
    return messageId;
  }

  /// [allowUnpredictedAdoption] must be false when a channel message is also
  /// awaiting its RESP_CODE_SENT, because that frame could belong to either.
  bool updateMessageFromSent(
    int ackHash,
    int timeoutMs, {
    bool allowUnpredictedAdoption = true,
  }) {
    final config = _config;
    if (config == null) return false;

    final ackHashHex = ackHash.toRadixString(16).padLeft(8, '0');

    // Try hash-based matching (fixes LoRa message drops causing mismatches)
    String? messageId = _expectedHashToMessageId.remove(ackHashHex);
    Contact? contact;

    if (messageId != null) {
      contact = _pendingContacts[messageId];
      final message = _pendingMessages[messageId];

      if (contact != null && message != null) {
        final shortText = message.text.length > 20
            ? '${message.text.substring(0, 20)}...'
            : message.text;
        config.debugLogService?.info(
          'RESP_CODE_SENT received: ACK hash $ackHashHex ✓ matched "$shortText" to ${contact.name}',
          tag: 'AckHash',
        );
      } else {
        config.debugLogService?.warn(
          'RESP_CODE_SENT: ACK hash $ackHashHex matched but message no longer pending',
          tag: 'AckHash',
        );
        messageId = null;
        contact = null;
      }
    }

    if (messageId == null || contact == null) {
      final adopted = _adoptUnpredictedSentHash(
        ackHashHex,
        config,
        allowed: allowUnpredictedAdoption,
      );
      if (adopted == null) return false;
      messageId = adopted;
      contact = _pendingContacts[adopted];
      if (contact == null) return false;
    }

    final message = _pendingMessages[messageId]!;
    _ackHashToMessageId[ackHashHex] = (
      messageId: messageId,
      timestamp: DateTime.now(),
      attemptIndex: message.retryCount,
      pathSelection: _selectionFromMessage(message),
    );

    // Add this ACK hash to the list of expected ACKs for this message (for history)
    _expectedAckHashes[messageId] ??= [];
    if (!_expectedAckHashes[messageId]!.any((hash) => hash == ackHash)) {
      _expectedAckHashes[messageId]!.add(ackHash);
    }

    // Calculate timeout: prefer ML prediction, then device-provided, then physics fallback
    final pathLengthValue = message.pathLength ?? contact.pathLength;

    // The radio's own estimate, carried in RESP_CODE_SENT, is not a second
    // opinion to be discarded. It is derived from the packet that actually went
    // on air, which this side only approximates: `calculateTimeout` is handed
    // `message.text.length`, 7 bytes for "Dm test", where the wire frame was 21
    // bytes before LoRa framing. Overwriting the radio outright is how a 3252 ms
    // estimate became a shorter local window and lost an ACK that came back at
    // 3448 ms. Take whichever is longer. (#316)
    int actualTimeout = timeoutMs;
    if (config.calculateTimeout != null) {
      final computed = config.calculateTimeout!(
        pathLengthValue,
        message.text.length,
        contactKey: contact.publicKeyHex,
      );
      actualTimeout = math.max(timeoutMs, computed);
    }
    // Never below the measured floor, and never above the ceiling: the radio's
    // value is unvalidated, and an absurd one would park this message in the
    // per-contact queue forever.
    actualTimeout = math
        .max(actualTimeout, _minAckWindowMs)
        .clamp(_minAckWindowMs, maxAckWindowMs);

    final updatedMessage = message.copyWith(
      status: MessageStatus.sent,
      expectedAckHash: ackHash,
      estimatedTimeoutMs: actualTimeout,
      sentAt: DateTime.now(),
    );

    _pendingMessages[messageId] = updatedMessage;
    config.updateMessage(updatedMessage);

    // Radio confirmed the send, the delivery-ack timer takes over from here.
    _sentConfirmationTimers.remove(messageId)?.cancel();
    _startTimeoutTimer(messageId, actualTimeout);
    return true;
  }

  /// How long a message may sit in [MessageStatus.awaitingAcceptance] before
  /// the client resolves it by itself.
  ///
  /// The radio holds an introduced DM until a person accepts it. Past this
  /// bound the message becomes [MessageStatus.notAccepted], which claims no
  /// reason, rather than sitting forever claiming to be waiting. Without that
  /// the new state would be #1223 with its sign flipped: a false "waiting"
  /// that nothing ever corrects.
  ///
  /// **This bound is what makes the state honest, not a stopgap until the
  /// firmware sends a revoke signal. Do not delete it when that signal
  /// arrives.** A signal is an optimization that tightens the bound, and it
  /// does not survive a dropped frame, a radio reboot, a BLE disconnect
  /// mid-hold, or a stock radio that never sends one. None of those is an edge
  /// case. The client has to be able to resolve its own state from what it can
  /// observe, which is the lesson of #1223 from the other end.
  ///
  /// A day covers someone seeing the request overnight and stops the chat from
  /// still claiming to be waiting a week later. Client policy, not a protocol
  /// value. (#1267/#1383)
  static const Duration maxAwaitingAcceptance = Duration(hours: 24);

  static Duration _awaitingAcceptanceBound = maxAwaitingAcceptance;

  /// The bound in force. Equal to [maxAwaitingAcceptance] except under a test
  /// that shortened it, because a day is not a thing a test can wait for and
  /// the alternative is asserting that a `Timer` object exists, which proves
  /// nothing about what it does.
  static Duration get awaitingAcceptanceBound => _awaitingAcceptanceBound;

  @visibleForTesting
  static void setAwaitingAcceptanceBoundForTest(Duration bound) =>
      _awaitingAcceptanceBound = bound;

  @visibleForTesting
  static void resetAwaitingAcceptanceBoundForTest() =>
      _awaitingAcceptanceBound = maxAwaitingAcceptance;

  final Map<String, Timer> _awaitingAcceptanceTimers = {};

  /// The radio sent this message as an introduction and is holding it until the
  /// recipient accepts it.
  ///
  /// Stops the retry machinery for this message and frees the per-contact
  /// queue, without discarding what a late ACK needs in order to match. Called
  /// by the connector when the radio reports a held introduction (#1384).
  /// Returns false when the message is not pending or has already resolved.
  bool markAwaitingAcceptance(String messageId) {
    final message = _pendingMessages[messageId];
    final contact = _pendingContacts[messageId];
    if (message == null || contact == null) return false;
    if (_resolvedMessages.contains(messageId)) return false;

    // No further attempts and no timeout-driven failure. A human acceptance is
    // not a 90-second event, which is all the ACK budget covers.
    _timeoutTimers.remove(messageId)?.cancel();
    _sentConfirmationTimers.remove(messageId)?.cancel();

    final updated = message.copyWith(status: MessageStatus.awaitingAcceptance);
    _pendingMessages[messageId] = updated;
    _config?.updateMessage(updated);

    // The message stays in `_pendingMessages` and `_expectedAckHashes` on
    // purpose: the accept arrives as the ordinary ACK and `handleAckReceived`
    // needs both to match it. Only the queue slot is released, because one
    // message is in flight per contact and holding that for a day would block
    // every later DM to this contact.
    _onMessageResolved(messageId, contact.publicKeyHex);

    _awaitingAcceptanceTimers[messageId] = Timer(
      awaitingAcceptanceBound,
      () => resolveNotAccepted(messageId),
    );
    notifyListeners();
    return true;
  }

  /// Resolves a held message to [MessageStatus.notAccepted].
  ///
  /// Called with a [reason] when the recipient's radio said why (`0xC5 0x21`,
  /// #1389), and with none when [maxAwaitingAcceptance] simply ran out. Those
  /// are different facts and the message records which one happened: a null
  /// reason renders no reason at all rather than a guessed one.
  ///
  /// Visible for tests so the bound can be exercised without a day's wait.
  void resolveNotAccepted(String messageId, {IntroRevokedReason? reason}) {
    _awaitingAcceptanceTimers.remove(messageId)?.cancel();
    final message = _pendingMessages[messageId];
    if (message == null) return;
    // An acceptance, a delivery or an earlier failure that arrived first wins:
    // only an outstanding message is resolved this way.
    //
    // `sent` is accepted as well as `awaitingAcceptance`, because a radio can
    // revoke a hold whose `0x20` never reached us -- a dropped frame, or a
    // reconnect between the two. Refusing that would leave the message on the
    // normal retry path to report a bare failure, when the radio has just said
    // precisely why it was not delivered. (#1389)
    if (message.status != MessageStatus.awaitingAcceptance &&
        message.status != MessageStatus.sent) {
      return;
    }

    // Whichever path got here, the message stops being retried: a revoke is
    // final. `markAwaitingAcceptance` already cancelled these for a held
    // message; for a `sent` one they are still armed.
    _timeoutTimers.remove(messageId)?.cancel();
    _sentConfirmationTimers.remove(messageId)?.cancel();

    final updated = message.copyWith(
      status: MessageStatus.notAccepted,
      introRevokedReason: reason,
    );
    _pendingMessages[messageId] = updated;
    _config?.updateMessage(updated);

    // Drop this message from `_activeMessages` before its `_pendingContacts`
    // entry goes.
    //
    // **This is not what unblocks the per-contact queue**, and a comment here
    // once said it was. The gate in `sendMessageWithRetry` resolves each
    // active id through `_pendingContacts`, so `_cleanupMessage` removing that
    // entry already makes the gate fall open -- removing this call leaves the
    // "next DM still goes out" test green, which is how the overstatement was
    // caught. What it actually prevents is a stale id accumulating in
    // `_activeMessages` for the life of the service, one per revoked send.
    final contact = _pendingContacts[messageId];
    if (contact != null) {
      _onMessageResolved(messageId, contact.publicKeyHex);
    }

    _cleanupMessage(messageId);
    notifyListeners();
  }

  /// The message an introduction report names, found by the ack hash the radio
  /// quoted, or null when nothing in flight matches.
  ///
  /// The `0x20`/`0x21` frames carry the same 4-byte expected ACK that
  /// `RESP_CODE_SENT` carried for that send, so this is an exact match and not
  /// a per-contact guess. Both maps are consulted because frame order is not
  /// guaranteed: once `RESP_CODE_SENT` has landed the hash is in
  /// [_ackHashToMessageId], and before that it is still the predicted hash in
  /// [_expectedHashToMessageId].
  ///
  /// **Non-destructive.** Neither map is consumed: the accept arrives later as
  /// the ordinary ACK for this same hash, and `handleAckReceived` needs the
  /// mapping intact to resolve it to delivered.
  ///
  /// **`_resolvedMessages` is deliberately NOT a filter here.** That set means
  /// "the per-contact queue slot is free", and `markAwaitingAcceptance` adds to
  /// it on purpose so a day-long hold does not block every later DM to that
  /// contact. A held message is therefore always in it, and filtering on it
  /// would make the `0x21` revoke that follows unmatchable -- the message would
  /// then sit claiming to be waiting until the 24-hour bound expired, which is
  /// the exact failure #1389 exists to prevent. The status check below is what
  /// rejects a finished message, and `_cleanupMessage` removes both the entry
  /// and its hash mappings once one is finished.
  ///
  /// Used by the connector to turn a radio report into a message id
  /// (#1384, #1389).
  String? pendingMessageIdForAckHash(int ackHash) {
    final ackHashHex = ackHash.toRadixString(16).padLeft(8, '0');

    for (final candidate in [
      _ackHashToMessageId[ackHashHex]?.messageId,
      _expectedHashToMessageId[ackHashHex],
    ]) {
      if (candidate == null) continue;
      final message = _pendingMessages[candidate];
      if (message == null) continue;
      switch (message.status) {
        case MessageStatus.pending:
        case MessageStatus.sent:
        case MessageStatus.awaitingAcceptance:
          return candidate;
        case MessageStatus.delivered:
        case MessageStatus.failed:
        case MessageStatus.notAccepted:
          continue;
      }
    }
    return null;
  }

  bool get hasPendingMessages => _pendingMessages.isNotEmpty;

  /// Update the stored contact snapshot for all pending messages to this contact.
  /// Call this when the contact's pathOverride changes so retries use the new path.
  void updatePendingContact(Contact contact) {
    final keys = _pendingContacts.entries
        .where((e) => e.value.publicKeyHex == contact.publicKeyHex)
        .map((e) => e.key)
        .toList();
    for (final key in keys) {
      _pendingContacts[key] = contact;
    }
  }

  void _startTimeoutTimer(String messageId, int timeoutMs) {
    _timeoutTimers[messageId]?.cancel();
    _timeoutTimers[messageId] = Timer(Duration(milliseconds: timeoutMs), () {
      _handleTimeout(messageId);
    });
  }

  void _cleanupMessage(String messageId) {
    _moveAckHashesToHistory(messageId);
    _ackHashToMessageId.removeWhere(
      (_, mapping) => mapping.messageId == messageId,
    );
    _expectedHashToMessageId.removeWhere((_, msgId) => msgId == messageId);
    _pendingMessages.remove(messageId);
    _pendingContacts.remove(messageId);
    _attemptPathHistory.remove(messageId);
    _lastPushedPath.remove(messageId);
    _awaitingAcceptanceTimers.remove(messageId)?.cancel();
    _timeoutTimers.remove(messageId);
    _sentConfirmationTimers.remove(messageId)?.cancel();
    _resolvedMessages.remove(messageId);
  }

  void _handleTimeout(String messageId) {
    final message = _pendingMessages[messageId];
    final contact = _pendingContacts[messageId];
    final config = _config;
    final selection = message != null ? _selectionFromMessage(message) : null;

    if (message == null || contact == null) {
      debugPrint(
        'Timeout fired but message $messageId no longer pending (likely already delivered)',
      );
      return;
    }

    // A held introduction is waiting on a person, not on the mesh, so neither a
    // retry nor a failure applies. `markAwaitingAcceptance` cancels this timer,
    // so reaching here means one was already in flight; the guard keeps a race
    // from marking a held message failed. Its own bound resolves it. (#1383)
    if (message.status == MessageStatus.awaitingAcceptance) {
      config?.debugLogService?.info(
        'Timeout ignored for "${message.messageId}": awaiting acceptance',
        tag: 'AckHash',
      );
      return;
    }

    final shortText = message.text.length > 20
        ? '${message.text.substring(0, 20)}...'
        : message.text;
    // Attempts are numbered from 1 in anything a human reads. `retryCount` is a
    // zero-based index, and printing it raw made the last attempt of five read
    // as "attempt 4", which reads as a sixth attempt that never came. It also
    // said "retrying" on the final timeout, when the message is being failed.
    final bool willRetry = message.retryCount < maxRetries - 1;
    config?.debugLogService?.warn(
      'Timeout: No ACK received for "$shortText" to ${contact.name} '
      '(attempt ${message.retryCount + 1} of $maxRetries)'
      '${willRetry ? ' → retrying' : ' → giving up, marking failed'}',
      tag: 'AckHash',
    );

    if (willRetry) {
      final backoffMs = 1000 * (1 << message.retryCount);

      if (selection != null) {
        _recordPathResultFromMessage(
          contact.publicKeyHex,
          message,
          selection,
          false,
          null,
        );
      }

      final updatedMessage = message.copyWith(
        retryCount: message.retryCount + 1,
        status: MessageStatus.pending,
      );

      _pendingMessages[messageId] = updatedMessage;
      config?.updateMessage(updatedMessage);

      config?.debugLogService?.info(
        'Scheduling retry for "$shortText" to ${contact.name} after ${backoffMs}ms backoff',
        tag: 'AckHash',
      );

      _timeoutTimers[messageId] = Timer(Duration(milliseconds: backoffMs), () {
        if (_pendingMessages.containsKey(messageId)) {
          _attemptSend(messageId);
        }
      });
    } else {
      // Max retries reached - mark as failed
      final failedMessage = message.copyWith(status: MessageStatus.failed);
      _pendingMessages[messageId] = failedMessage;

      // No path clear here. The final attempt itself floods, which already
      // cleared the stored path and gave the mesh its chance to teach the radio
      // a new one. Clearing again after the fact could only ever have helped
      // the NEXT message, which is why `clearPathOnMaxRetry` is retired (R3).
      // (#1223)
      _recordPathResultFromMessage(
        contact.publicKeyHex,
        message,
        selection,
        false,
        null,
      );

      config?.updateMessage(failedMessage);

      notifyListeners();

      _onMessageResolved(messageId, contact.publicKeyHex);

      // Keep message in pending maps for 30s grace period so late ACKs
      // can still match and update the message to delivered.
      _timeoutTimers[messageId] = Timer(const Duration(seconds: 30), () {
        _cleanupMessage(messageId);
      });
    }
  }

  void _moveAckHashesToHistory(String messageId) {
    final ackHashes = _expectedAckHashes.remove(messageId);
    if (ackHashes != null && ackHashes.isNotEmpty) {
      _ackHistory.add(
        _AckHistoryEntry(
          messageId: messageId,
          ackHashes: ackHashes,
          timestamp: DateTime.now(),
        ),
      );

      while (_ackHistory.length > maxAckHistorySize) {
        _ackHistory.removeAt(0);
      }
    }
  }

  bool _checkAckHistory(int ackHash) {
    for (final entry in _ackHistory) {
      for (final expectedHash in entry.ackHashes) {
        if (expectedHash == ackHash) {
          return true;
        }
      }
    }
    return false;
  }

  void handleAckReceived(int ackHash, int tripTimeMs) {
    final config = _config;
    String? matchedMessageId;
    int? matchedAttemptIndex;
    PathSelection? matchedPathSelection;
    final ackHashHex = ackHash.toRadixString(16).padLeft(8, '0');

    // Clean up old ACK hash mappings (older than 15 minutes)
    final cutoffTime = DateTime.now().subtract(const Duration(minutes: 15));
    final hashesToRemove = <String>[];
    for (var entry in _ackHashToMessageId.entries) {
      if (entry.value.timestamp.isBefore(cutoffTime)) {
        hashesToRemove.add(entry.key);
      }
    }
    for (var hash in hashesToRemove) {
      _ackHashToMessageId.remove(hash);
    }

    // Use direct O(1) lookup via ACK hash mapping
    final mapping = _ackHashToMessageId[ackHashHex];
    if (mapping != null) {
      matchedMessageId = mapping.messageId;
      matchedAttemptIndex = mapping.attemptIndex;
      matchedPathSelection = mapping.pathSelection;
    } else {
      config?.debugLogService?.warn(
        'PUSH_CODE_SEND_CONFIRMED: ACK hash $ackHashHex not found in direct mapping, trying fallback',
        tag: 'AckHash',
      );
      // Fallback: Check against ALL expected ACK hashes (from all retry attempts)
      for (var entry in _expectedAckHashes.entries) {
        final messageId = entry.key;
        final expectedHashes = entry.value;

        for (final expectedHash in expectedHashes) {
          if (expectedHash == ackHash) {
            matchedMessageId = messageId;
            matchedAttemptIndex = expectedHashes.indexOf(expectedHash);
            break;
          }
        }

        if (matchedMessageId != null) break;
      }
    }

    if (matchedMessageId != null) {
      final message = _pendingMessages[matchedMessageId];
      if (message == null) {
        _ackHashToMessageId.remove(ackHashHex);
        return;
      }
      final contact = _pendingContacts[matchedMessageId];
      final ackedAttempt = matchedAttemptIndex ?? message.retryCount;
      final selection = matchedPathSelection ?? _selectionFromMessage(message);

      final shortText = message.text.length > 20
          ? '${message.text.substring(0, 20)}...'
          : message.text;
      config?.debugLogService?.info(
        'PUSH_CODE_SEND_CONFIRMED: ACK hash $ackHashHex ✓ "$shortText" delivered to ${contact?.name ?? "unknown"} on attempt $ackedAttempt in ${tripTimeMs}ms',
        tag: 'AckHash',
      );

      _timeoutTimers[matchedMessageId]?.cancel();

      final deliveredMessage = message.copyWith(
        status: MessageStatus.delivered,
        deliveredAt: DateTime.now(),
        tripTimeMs: tripTimeMs,
      );

      final wasAlreadyResolved = _resolvedMessages.contains(matchedMessageId);

      _cleanupMessage(matchedMessageId);

      config?.updateMessage(deliveredMessage);

      if (contact != null) {
        _recordPathResultFromMessage(
          contact.publicKeyHex,
          message,
          selection,
          true,
          tripTimeMs,
        );
        if (config?.onDeliveryObserved != null &&
            tripTimeMs > 0 &&
            message.pathLength != null) {
          config!.onDeliveryObserved!(
            contact.publicKeyHex,
            message.pathLength!,
            message.text.length,
            tripTimeMs,
          );
        }
        if (!wasAlreadyResolved) {
          _onMessageResolved(matchedMessageId, contact.publicKeyHex);
        }
      }

      notifyListeners();
    } else {
      if (_checkAckHistory(ackHash)) {
        config?.debugLogService?.info(
          'PUSH_CODE_SEND_CONFIRMED: ACK hash $ackHashHex matched a recently completed message (duplicate ACK)',
          tag: 'AckHash',
        );
      } else {
        config?.debugLogService?.error(
          'PUSH_CODE_SEND_CONFIRMED: ACK hash $ackHashHex has no matching message!',
          tag: 'AckHash',
        );
        debugPrint('No matching message found for ACK: $ackHashHex');
      }
    }
  }

  String? getContactKeyForAckHash(int ackHash) {
    for (var entry in _pendingMessages.entries) {
      final message = entry.value;
      if (message.expectedAckHash != null &&
          message.expectedAckHash == ackHash) {
        final contact = _pendingContacts[entry.key];
        return contact?.publicKeyHex;
      }
    }
    return null;
  }

  int calculateDefaultTimeout(Contact contact) {
    if (contact.pathLength < 0) {
      return 15000;
    } else {
      return 3000 + (3000 * contact.pathLength);
    }
  }

  void _recordPathResultFromMessage(
    String contactKey,
    Message message,
    PathSelection? selection,
    bool success,
    int? tripTimeMs,
  ) {
    final callback = _config?.recordPathResult;
    if (callback == null) return;
    final recordSelection = selection ?? _selectionFromMessage(message);
    if (recordSelection == null) return;
    callback(contactKey, recordSelection, success, tripTimeMs);
  }

  PathSelection? _selectionFromMessage(Message message) {
    if (message.pathLength != null && message.pathLength! < 0) {
      return const PathSelection(pathBytes: [], hopCount: -1, useFlood: true);
    }
    if (message.pathBytes.isEmpty && message.pathLength == null) {
      return null;
    }
    return PathSelection(
      pathBytes: message.pathBytes,
      hopCount: message.pathLength ?? message.pathBytes.length,
      useFlood: false,
    );
  }

  @override
  void dispose() {
    for (var timer in _timeoutTimers.values) {
      timer.cancel();
    }
    _timeoutTimers.clear();
    for (var timer in _sentConfirmationTimers.values) {
      timer.cancel();
    }
    _sentConfirmationTimers.clear();
    for (var timer in _awaitingAcceptanceTimers.values) {
      timer.cancel();
    }
    _awaitingAcceptanceTimers.clear();
    _pendingMessages.clear();
    _pendingContacts.clear();
    _attemptPathHistory.clear();
    _expectedAckHashes.clear();
    _ackHistory.clear();
    _ackHashToMessageId.clear();
    _sendQueue.clear();
    _activeMessages.clear();
    _resolvedMessages.clear();
    super.dispose();
  }
}
