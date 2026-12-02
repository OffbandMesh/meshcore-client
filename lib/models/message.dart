import 'dart:typed_data';
import '../connector/meshcore_protocol.dart';
import '../connector/offband_dm_intro.dart';
import '../helpers/reaction_helper.dart';
import 'translation_support.dart';

/// Outgoing message state.
///
/// **Append only.** `message_store.dart` persists `status.index` and reads it
/// back as `MessageStatus.values[i]`, so inserting a value anywhere but the end
/// silently reinterprets every stored message.
///
/// [awaitingAcceptance] and [notAccepted] exist for single-key DM
/// introductions (#1267, firmware #2327). A recipient that does not hold the
/// sender's key holds the message until a person accepts it, and the ACK comes
/// back only then. That is not a 90-second event, which is all the retry budget
/// covers, so without a state of its own an introduced DM is reported failed
/// and then delivered: the defect #1223 and #316 closed.
///
/// [notAccepted] is the honest terminal state when nobody accepts. It does not
/// claim a reason, because the client cannot tell a refusal from a phone left
/// in a pocket.
enum MessageStatus {
  pending,
  sent,
  delivered,
  failed,
  awaitingAcceptance,
  notAccepted,
}

class Message {
  static const Object _unset = Object();

  final Uint8List senderKey;
  final String text;
  final DateTime timestamp;
  final bool isOutgoing;
  final bool isCli;

  /// True when this is an inbound remote-CLI COMMAND (TXT type 3) another
  /// contact sent to run on our radio, as opposed to [isCli] (a CLI data
  /// reply). Rendered distinctly and never SMAZ-decoded (#890).
  final bool isCliCommand;
  final MessageStatus status;
  final String? originalText;
  final String? translatedText;
  final String? translatedLanguageCode;
  final MessageTranslationStatus translationStatus;
  final String? translationModelId;

  // NEW: Retry logic fields
  final String messageId;
  final int retryCount;
  final int? estimatedTimeoutMs;
  final int? expectedAckHash;
  final DateTime? sentAt;
  final DateTime? deliveredAt;
  final int? tripTimeMs;
  final int? pathLength;
  final Uint8List pathBytes;
  final Map<String, int> reactions;

  /// Emoji to the list of sender names who reacted with it (#383).
  ///
  /// Additive over [reactions]: the count map is still written and read so an
  /// older build degrades to "counts work, names missing" rather than failing
  /// to load. Reactions recorded before this field existed appear in
  /// [reactions] with no matching entry here.
  final Map<String, List<String>> reactionSenders;
  final Map<String, MessageStatus> reactionStatuses;
  final Uint8List fourByteRoomContactKey;

  /// Local wall-clock time this message's frame arrived, set at ingest.
  /// Null for outgoing messages and records stored before #285, never
  /// fabricated. [timestamp] is the SENDER's claimed time; this is ours.
  final DateTime? rxTime;

  /// RX signal-to-noise in dB for the received frame, captured from the v3
  /// contact-msg-recv frame. Null for outgoing messages, pre-v3 firmware, and
  /// records stored before #438, never fabricated. (#438)
  final double? snr;

  /// RX signal strength in dBm. Null until firmware populates it, the wire
  /// currently sends a reserved 0 byte here, so we do NOT read it yet (#439).
  final int? rssi;

  /// True if this frame arrived flood-routed (path_len = hop count); false if
  /// it came direct/point-to-point (firmware sends path_len 0xFF for that,
  /// MyMesh.cpp:545). Null for outgoing/pre-#438 records. Drives the Path
  /// screen's "direct (routed)" vs "flood, N hops" label. (#438)
  final bool? isFloodRoute;

  /// The radio's error code when it refused this outgoing message outright
  /// (RESP_CODE_ERR instead of RESP_CODE_SENT), so a failed bubble can say
  /// why. Null otherwise. (#1028)
  final int? radioErrorCode;

  /// Why a held introduction ended without being accepted, as the recipient's
  /// radio reported it over `0xC5 0x21`. Null on every other message, and null
  /// on a [MessageStatus.notAccepted] message the client resolved by its own
  /// 24-hour bound or whose reason byte this build does not know. (#1389)
  ///
  /// Null is never rendered as a reason. "Nobody answered" and "the radio did
  /// not say" are different facts, and only the radio can state the first.
  final IntroRevokedReason? introRevokedReason;

  Message({
    required this.senderKey,
    required this.text,
    required this.timestamp,
    required this.isOutgoing,
    this.isCli = false,
    this.isCliCommand = false,
    this.status = MessageStatus.pending,
    String? messageId,
    this.originalText,
    this.translatedText,
    this.translatedLanguageCode,
    this.translationStatus = MessageTranslationStatus.none,
    this.translationModelId,
    this.retryCount = 0,
    this.estimatedTimeoutMs,
    this.expectedAckHash,
    this.sentAt,
    this.deliveredAt,
    this.tripTimeMs,
    this.pathLength,
    Uint8List? pathBytes,
    Uint8List? fourByteRoomContactKey,
    Map<String, int>? reactions,
    Map<String, List<String>>? reactionSenders,
    Map<String, MessageStatus>? reactionStatuses,
    this.rxTime,
    this.snr,
    this.rssi,
    this.isFloodRoute,
    this.radioErrorCode,
    this.introRevokedReason,
  }) : messageId =
           messageId ??
           '${timestamp.millisecondsSinceEpoch}_${pubKeyToHex(senderKey)}_${text.hashCode}',
       pathBytes = pathBytes ?? Uint8List(0),
       fourByteRoomContactKey = fourByteRoomContactKey ?? Uint8List(0),
       reactions = reactions ?? {},
       reactionSenders = reactionSenders ?? {},
       reactionStatuses = reactionStatuses ?? {};

  String get senderKeyHex => pubKeyToHex(senderKey);

  Message copyWith({
    MessageStatus? status,
    int? retryCount,
    int? estimatedTimeoutMs,
    int? expectedAckHash,
    DateTime? sentAt,
    DateTime? deliveredAt,
    int? tripTimeMs,
    int? pathLength,
    Uint8List? pathBytes,
    bool? isCli,
    bool? isCliCommand,
    Object? originalText = _unset,
    Object? translatedText = _unset,
    Object? translatedLanguageCode = _unset,
    MessageTranslationStatus? translationStatus,
    Object? translationModelId = _unset,
    Map<String, int>? reactions,
    Map<String, List<String>>? reactionSenders,
    Map<String, MessageStatus>? reactionStatuses,
    Uint8List? fourByteRoomContactKey,
    DateTime? rxTime,
    double? snr,
    int? rssi,
    bool? isFloodRoute,
    Object? radioErrorCode = _unset,
    Object? introRevokedReason = _unset,
  }) {
    return Message(
      senderKey: senderKey,
      text: text,
      timestamp: timestamp,
      isOutgoing: isOutgoing,
      isCli: isCli ?? this.isCli,
      isCliCommand: isCliCommand ?? this.isCliCommand,
      status: status ?? this.status,
      messageId: messageId,
      originalText: originalText == _unset
          ? this.originalText
          : originalText as String?,
      translatedText: translatedText == _unset
          ? this.translatedText
          : translatedText as String?,
      translatedLanguageCode: translatedLanguageCode == _unset
          ? this.translatedLanguageCode
          : translatedLanguageCode as String?,
      translationStatus: translationStatus ?? this.translationStatus,
      translationModelId: translationModelId == _unset
          ? this.translationModelId
          : translationModelId as String?,
      retryCount: retryCount ?? this.retryCount,
      estimatedTimeoutMs: estimatedTimeoutMs ?? this.estimatedTimeoutMs,
      expectedAckHash: expectedAckHash ?? this.expectedAckHash,
      sentAt: sentAt ?? this.sentAt,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      tripTimeMs: tripTimeMs ?? this.tripTimeMs,
      pathLength: pathLength ?? this.pathLength,
      pathBytes: pathBytes ?? this.pathBytes,
      reactions: reactions ?? this.reactions,
      reactionSenders: reactionSenders ?? this.reactionSenders,
      reactionStatuses: reactionStatuses ?? this.reactionStatuses,
      fourByteRoomContactKey:
          fourByteRoomContactKey ?? this.fourByteRoomContactKey,
      rxTime: rxTime ?? this.rxTime,
      snr: snr ?? this.snr,
      rssi: rssi ?? this.rssi,
      isFloodRoute: isFloodRoute ?? this.isFloodRoute,
      // A resend moves the status off failed, and the old reason goes with it.
      radioErrorCode: radioErrorCode == _unset
          ? (status == null || status == MessageStatus.failed
                ? this.radioErrorCode
                : null)
          : radioErrorCode as int?,
      // Same rule for the introduction reason: it describes a hold that has
      // ended, so a status change away from notAccepted drops it. (#1389)
      introRevokedReason: introRevokedReason == _unset
          ? (status == null || status == MessageStatus.notAccepted
                ? this.introRevokedReason
                : null)
          : introRevokedReason as IntroRevokedReason?,
    );
  }

  static Message? fromFrame(Uint8List frame, Uint8List selfPubKey) {
    if (frame.length < msgTextOffset + 1) return null;
    final reader = BufferReader(frame);
    try {
      final code = reader.readByte();
      if (code != respCodeContactMsgRecv && code != respCodeContactMsgRecvV3) {
        return null;
      }

      final senderKey = reader.readBytes(pubKeySize);
      final timestampRaw = reader.readInt32LE();
      final flags = reader.readByte();
      if ((flags >> 2) != txtTypePlain) {
        return null;
      }
      final text = reader.readCString();

      return Message(
        senderKey: senderKey,
        text: text,
        timestamp: DateTime.fromMillisecondsSinceEpoch(timestampRaw * 1000),
        isOutgoing: false,
        isCli: false,
        status: MessageStatus.delivered,
        pathBytes: Uint8List(0),
        rxTime: DateTime.now(),
      );
    } catch (e) {
      return null;
    }
  }

  static Message outgoing(
    Uint8List recipientKey,
    String text, {
    String? originalText,
    String? translatedLanguageCode,
    String? translationModelId,
    int? pathLength,
    Uint8List? pathBytes,
  }) {
    return Message(
      senderKey: recipientKey,
      text: text,
      originalText: originalText,
      translatedLanguageCode: translatedLanguageCode,
      translationModelId: translationModelId,
      timestamp: DateTime.now(),
      isOutgoing: true,
      isCli: false,
      status: MessageStatus.pending,
      pathLength: pathLength,
      pathBytes: pathBytes,
    );
  }

  static ReactionInfo? parseReaction(String text) {
    return ReactionHelper.parseReaction(text);
  }
}
