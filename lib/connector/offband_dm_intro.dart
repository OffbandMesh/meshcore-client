/// Single-key DM introductions over `0xC5` `0x1E`-`0x22`, gated on capability
/// advert tag `0x09` (firmware #2327, client epic
/// [#1267](https://github.com/OffbandMesh/meshcore-client/issues/1267)).
///
/// A MeshCore DM only decrypts when both radios hold each other's key. An
/// introduction lets a sender go first: the recipient's radio verifies it,
/// **holds the message**, and offers the sender as a contact. The held message
/// is delivered, and its ACK sent, only once a person accepts.
///
/// The owner's ruling was option B with a capability split: the new states and
/// these frames exist only between Offband parts, and a non-Offband radio keeps
/// today's behaviour exactly. That is why this is a set of `0xC5` sub-codes
/// under an advert tag rather than a change to a shared frame, and it is what
/// makes #2327's "a stock client keeps working unchanged" hold by construction.
///
/// THE AUTHORITY for every number here is firmware
/// `examples/companion_radio/OffbandConfigProtocol.h`, reserved by
/// OffbandMesh/meshcore-firmware#2432 (PR #2433). The numbers were held
/// unassigned in this file until that PR merged, because allocation is
/// merge-ordered: #1990 and #606 each took `0x18`/`0x19` from a plan draft and
/// collided head-on. Do not take a number from an Agent Mail message.
///
/// ```
/// DMINTRO_GET    [0xC5][0x1E]                    -> [0xC5][0x1E][mode][signal]
/// DMINTRO_SET    [0xC5][0x1F][mode][signal]      -> echo
/// INTRO_HELD     [0xC5][0x20][ack:4 LE]          radio -> client, UNSOLICITED
/// INTRO_REVOKED  [0xC5][0x21][ack:4 LE][reason]  radio -> client, UNSOLICITED
/// INTRO_DECLINE  [0xC5][0x22][pubkey:32]         -> echo
/// ```
///
/// `ack` is the same 4-byte expected ACK that `RESP_CODE_SENT` carries for that
/// send, so a report is correlated by ack hash. Delivery needs no new frame:
/// the ordinary `PUSH_CODE_SEND_CONFIRMED` for that ack resolves it.
library;

import 'dart:typed_data';

import 'meshcore_protocol.dart';
import 'offband_device_ui.dart';

/// Capability advert tag: this radio sends and accepts introductions, and will
/// emit `0x20`/`0x21` once the client opts in with `0x1F`. Length 0 -- the
/// values are read with `0x1E`.
///
/// Tag-gated with no caps-bit fallback, and that is not an oversight: caps byte
/// 2 is full, and the tag was reserved in the same change as the sub-codes, so
/// no firmware exists that can introduce but cannot advertise.
const int offbandInfoTagDmIntro = 0x09;

const int offbandUiDmIntroGet = 0x1E;
const int offbandUiDmIntroSet = 0x1F;
const int offbandUiIntroHeld = 0x20;
const int offbandUiIntroRevoked = 0x21;
const int offbandUiIntroDecline = 0x22;

/// What the RECIPIENT's radio does with a DM from a sender whose key it does
/// not hold. A recipient-side setting, stored on the radio.
///
/// The client never picks a value of its own: [MeshCoreConnector] writes back
/// whatever the radio reported, with the signal flag flipped on. A client that
/// defaulted this would silently change a setting the user set on the device.
enum DmIntroMode {
  /// Introductions refused. An unknown sender's DM is dropped as it is today.
  off(0x00),

  /// Hold the message and ask a person. The firmware default.
  ask(0x01),

  /// Add the sender on arrival and deliver immediately.
  auto(0x02);

  const DmIntroMode(this.stored);

  /// The wire byte. Never built by hand.
  final int stored;

  /// Null for a byte this build does not know, which is never coerced to a
  /// nearby value: a firmware that grows a fourth mode must not have it read
  /// as one of these three.
  static DmIntroMode? fromStored(int stored) {
    for (final m in DmIntroMode.values) {
      if (m.stored == stored) return m;
    }
    return null;
  }
}

/// Why the recipient's radio gave up on a held introduction.
///
/// Wire values 1-5, from the reservation. `0` is not a reason.
enum IntroRevokedReason {
  /// The hold queue was full, or this sender hit its per-sender cap.
  queueFull(0x01),

  /// Nobody answered in time and the radio dropped it.
  expired(0x02),

  /// A person declined the introduction.
  declined(0x03),

  /// The sender is blocked on that radio.
  blocked(0x04),

  /// That radio has introductions turned off ([DmIntroMode.off]).
  introductionsOff(0x05);

  const IntroRevokedReason(this.stored);

  final int stored;

  /// Null for an unknown byte. The caller still resolves the message -- the
  /// radio has spoken and the hold is over -- but shows no reason rather than
  /// guessing at one.
  static IntroRevokedReason? fromStored(int stored) {
    for (final r in IntroRevokedReason.values) {
      if (r.stored == stored) return r;
    }
    return null;
  }
}

/// A radio's introduction settings, as `0x1E` or the `0x1F` echo reports them.
class DmIntroSettings {
  const DmIntroSettings({required this.mode, required this.signalEnabled});

  /// The recipient-side behaviour this radio is set to.
  final DmIntroMode mode;

  /// Whether this radio will send `0x20`/`0x21` to this connection.
  ///
  /// **Resets to off on every new connection**, radio-side, so a stock client
  /// is never sent frames it cannot read. The client opts in again after each
  /// connect; see `MeshCoreConnector.enableDmIntroSignals`.
  final bool signalEnabled;

  DmIntroSettings copyWith({DmIntroMode? mode, bool? signalEnabled}) =>
      DmIntroSettings(
        mode: mode ?? this.mode,
        signalEnabled: signalEnabled ?? this.signalEnabled,
      );

  @override
  String toString() =>
      'DmIntroSettings(mode=${mode.name}, signal=${signalEnabled ? 'on' : 'off'})';
}

/// A `0x21` report: the ack it names, and why the hold ended.
class IntroRevokedReport {
  const IntroRevokedReport({
    required this.ackHash,
    required this.reason,
    required this.rawReason,
  });

  /// The expected ACK hash `RESP_CODE_SENT` carried for that send.
  final int ackHash;

  /// Null when [rawReason] is a value this build does not know.
  final IntroRevokedReason? reason;

  /// The byte as it arrived, kept so an unknown reason can be logged exactly
  /// rather than described as "unknown".
  final int rawReason;

  @override
  String toString() =>
      'IntroRevokedReport(ack=${ackHash.toRadixString(16).padLeft(8, '0')}, '
      'reason=${reason?.name ?? 'unknown(0x${rawReason.toRadixString(16).padLeft(2, '0')})'})';
}

int _uint32LE(List<int> frame, int offset) =>
    frame[offset] |
    (frame[offset + 1] << 8) |
    (frame[offset + 2] << 16) |
    (frame[offset + 3] << 24);

/// Read this radio's introduction settings. Zero payload.
Uint8List buildDmIntroGetFrame() =>
    Uint8List.fromList([cmdOffbandDeviceUi, offbandUiDmIntroGet]);

/// Write both settings. There is one SET for the pair, so a caller changing one
/// must pass the other as the radio reported it.
Uint8List buildDmIntroSetFrame({
  required DmIntroMode mode,
  required bool signal,
}) => Uint8List.fromList([
  cmdOffbandDeviceUi,
  offbandUiDmIntroSet,
  mode.stored,
  signal ? 0x01 : 0x00,
]);

/// Decline a pending introduction from [publicKey], recipient-side.
Uint8List buildIntroDeclineFrame(Uint8List publicKey) {
  if (publicKey.length != 32) {
    throw ArgumentError.value(
      publicKey.length,
      'publicKey.length',
      'must be exactly 32 bytes',
    );
  }
  return Uint8List.fromList([
    cmdOffbandDeviceUi,
    offbandUiIntroDecline,
    ...publicKey,
  ]);
}

/// Parse a `0x1E` or `0x1F` settings reply. Null when the frame is not one of
/// those, is short, or carries a byte this build cannot read.
///
/// A mode byte outside 0-2, or a signal byte outside 0-1, returns null rather
/// than a partly-guessed record: the two bytes come from the same device and a
/// radio that sent one value we cannot read is not a radio to infer the other
/// from.
DmIntroSettings? parseDmIntroSettingsReply(List<int> frame) {
  if (frame.length < 4) return null;
  if (frame[0] != respCodeOffbandDeviceUi) return null;
  if (frame[1] != offbandUiDmIntroGet && frame[1] != offbandUiDmIntroSet) {
    return null;
  }
  final mode = DmIntroMode.fromStored(frame[2]);
  if (mode == null) return null;
  if (frame[3] != 0x00 && frame[3] != 0x01) return null;
  return DmIntroSettings(mode: mode, signalEnabled: frame[3] == 0x01);
}

/// Parse a `0x20` held-introduction report into the ack hash it names. Null
/// when the frame is not one, or is too short to carry the ack.
///
/// Trailing bytes are tolerated and ignored, so a firmware that later appends a
/// field does not lose the report it already sends.
int? parseIntroHeldReply(List<int> frame) {
  if (frame.length < 6) return null;
  if (frame[0] != respCodeOffbandDeviceUi) return null;
  if (frame[1] != offbandUiIntroHeld) return null;
  return _uint32LE(frame, 2);
}

/// Parse a `0x21` revoked report. Null when the frame is not one or is short.
///
/// An unknown reason byte is kept rather than rejected: the hold has ended
/// either way, and dropping the frame would leave the message claiming to be
/// waiting until the client's own 24-hour bound expires.
IntroRevokedReport? parseIntroRevokedReply(List<int> frame) {
  if (frame.length < 7) return null;
  if (frame[0] != respCodeOffbandDeviceUi) return null;
  if (frame[1] != offbandUiIntroRevoked) return null;
  final raw = frame[6];
  return IntroRevokedReport(
    ackHash: _uint32LE(frame, 2),
    reason: IntroRevokedReason.fromStored(raw),
    rawReason: raw,
  );
}

/// Parse the `0x22` decline echo into the key it names. Null when the frame is
/// not one or does not carry a full key.
Uint8List? parseIntroDeclineReply(List<int> frame) {
  if (frame.length < 34) return null;
  if (frame[0] != respCodeOffbandDeviceUi) return null;
  if (frame[1] != offbandUiIntroDecline) return null;
  return Uint8List.fromList(frame.sublist(2, 34));
}

/// `INTRO_INBOUND`: who is waiting on THIS radio, and how many messages.
///
/// The recipient's half. Everything above goes to the sender's client; this is
/// the only frame that tells the holding radio's own client that a request is
/// waiting, from whom, and how many (firmware Epic F,
/// OffbandMesh/meshcore-firmware#2490, task F2 #2494, plan section 3c on
/// `firmware-base`).
///
/// **CLAIMED, NOT YET MERGED on the firmware side.** Section 3c is merged and
/// approved and fixes this layout; the number is still the header's "next
/// free" and F2 allocates it. Firmware's own registry documents a claim this
/// way rather than leaving it invisible, which is what the `0x18`/`0x19`
/// collision was caused by. `offband_subcode_registry_test.dart` records it as
/// claimed-unmerged so the claim is checkable. If F2 lands on a different
/// number, this constant and that table are the only things that move.
const int offbandUiIntroInbound = 0x23;

/// One sender waiting on this radio, from a `0x23` frame.
class IntroInboundReport {
  const IntroInboundReport({
    required this.publicKey,
    required this.held,
    required this.name,
  });

  /// The waiting sender's full 32-byte key.
  final Uint8List publicKey;

  /// How many of their messages this radio is holding. Zero means nothing is
  /// waiting from them any more, so the client clears the request.
  final int held;

  /// The name the sender signed, or the radio's own `intro-XXYYZZ` fallback
  /// when its pending list has forgotten them. Empty when [held] is 0, because
  /// a clear carries no name.
  ///
  /// **Not a verified identity.** The signature proves the key owns the name,
  /// not that the name is true, so whatever renders this shows key context
  /// beside it and never implies the name was checked (#645, #751).
  final String name;

  bool get isClear => held == 0;

  @override
  String toString() =>
      'IntroInboundReport(${pubKeyToHex(publicKey).substring(0, 12)}…, '
      'held=$held, name="$name")';
}

/// The result of reading a `0x23` frame: one sender, or a sweep marker.
///
/// A marker carries an all-zero key, which is never a real sender, and is
/// returned as its own thing rather than as a report with a zero key, so a
/// caller cannot mistake it for somebody waiting. `held` says which marker it
/// is: 0xFF opens a sweep, 0 closes it. Reading every zero key as the end was
/// #1473, where the frame announcing a sweep wiped the requests that sweep was
/// about to re-offer.
sealed class IntroInbound {
  const IntroInbound();
}

class IntroInboundSender extends IntroInbound {
  const IntroInboundSender(this.report);
  final IntroInboundReport report;
}

/// The sweep is beginning. What is on screen is now unconfirmed: each `0x23`
/// that follows confirms one sender, and [IntroInboundSweepEnd] drops the rest.
///
/// Firmware opens every sweep with this (`kInboundStartHeld` in
/// `src/helpers/IntroOffer.h`), which is why the client marks requests
/// unconfirmed here rather than at a `0x1F` echo: the marker is part of the
/// sweep itself, so it cannot be mistaken for a settings reply that arrives
/// for some other reason.
class IntroInboundSweepStart extends IntroInbound {
  const IntroInboundSweepStart();
}

class IntroInboundSweepEnd extends IntroInbound {
  const IntroInboundSweepEnd();
}

/// `held` on the all-zero key that opens a sweep. Not a count: no sender holds
/// 255 messages, and the value is the firmware's own `kInboundStartHeld`.
const int introInboundStartHeld = 0xFF;

/// Parse a `0x23` frame. Null when it is not one, is short, the declared name
/// length runs past the frame, or an all-zero key carries a `held` that names
/// neither marker.
///
/// `[0xC5][0x23][pubkey:32][held][name_len][name:name_len]`
///
/// A sweep is `start`, one frame per held sender, `end`.
///
/// The name is passed through as the radio sent it: not NUL-terminated, not
/// validated, 1 to 31 bytes. A declared length that does not fit is a refusal
/// rather than a truncation, because a half-read name is a different name.
IntroInbound? parseIntroInbound(List<int> frame) {
  if (frame.length < 36) return null;
  if (frame[0] != respCodeOffbandDeviceUi) return null;
  if (frame[1] != offbandUiIntroInbound) return null;

  final key = Uint8List.fromList(frame.sublist(2, 34));
  final held = frame[34];
  final nameLen = frame[35];
  if (36 + nameLen > frame.length) return null;

  if (key.every((b) => b == 0)) {
    // A marker, and which one is in `held`. Anything else on an all-zero key
    // is a frame this build cannot read: refused rather than resolved to the
    // nearer marker, because guessing "end" there would drop the whole list on
    // a frame we did not understand.
    return switch (held) {
      introInboundStartHeld => const IntroInboundSweepStart(),
      0 => const IntroInboundSweepEnd(),
      _ => null,
    };
  }

  if (nameLen > 31) return null;
  return IntroInboundSender(
    IntroInboundReport(
      publicKey: key,
      held: held,
      name: String.fromCharCodes(frame.sublist(36, 36 + nameLen)),
    ),
  );
}
