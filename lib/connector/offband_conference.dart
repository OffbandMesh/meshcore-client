/// The Queen City Con switch over `0xC5` `0x24`/`0x25`, gated on capability
/// advert tag `0x0A` (client #1466, firmware #2642 under Epic Y #2632).
///
/// The GUI boards carry the switch under their own Settings › Experimental.
/// Turning it on adds the conference channels the radio does not already hold;
/// turning it off removes nothing. This is the same switch, flipped from the
/// phone.
///
/// THE AUTHORITY for every number here is firmware
/// `examples/companion_radio/OffbandConfigProtocol.h` on `firmware-base`,
/// merged in PR OffbandMesh/meshcore-firmware#2650 (`be98231b`, 2026-12-26).
/// The replies are built by firmware `helpers/ConferenceFrames.h`.
///
/// ```
/// CONF_GET  [0xC5][0x24]      -> [0xC5][0x24][on]
/// CONF_SET  [0xC5][0x25][on]  -> [0xC5][0x25][on][joined][already][skipped]
/// no switch                   -> [0xC5][0x7F][1]
/// malformed SET               -> [0xC5][0x7F][5]
/// ```
///
/// The SET reply's `on` is the value the radio RE-READ after the write, never
/// an echo, so the client renders that byte and not what it asked for.
library;

import 'dart:typed_data';

import 'offband_device_ui.dart';

/// Capability advert tag: this radio has the switch. Length 0, the value is
/// read with [offbandUiConfGet]. Absent means no switch, not "off".
const int offbandInfoTagConference = 0x0A;

const int offbandUiConfGet = 0x24;
const int offbandUiConfSet = 0x25;

/// What a SET to on did to the radio's channel table. A SET to off reports
/// all three as zero.
class ConferenceJoinCounts {
  const ConferenceJoinCounts({
    required this.joined,
    required this.already,
    required this.skipped,
  });

  /// Conference channels this SET added.
  final int joined;

  /// Conference channels the radio already held, matched by key, so one the
  /// user renamed still counts.
  final int already;

  /// Conference channels that did not fit: no free slot, or the write failed.
  final int skipped;

  @override
  String toString() => 'joined=$joined already=$already skipped=$skipped';
}

/// A `0x24` or `0x25` reply. [counts] is non-null only for a SET reply.
class ConferenceReply {
  const ConferenceReply({required this.on, this.counts});

  /// The switch as the radio stores it.
  final bool on;

  final ConferenceJoinCounts? counts;

  bool get isSet => counts != null;

  @override
  String toString() =>
      'ConferenceReply(on=$on${counts == null ? '' : ', $counts'})';
}

/// A SET reply beside the value that SET asked for.
class ConferenceSetOutcome {
  const ConferenceSetOutcome({required this.requested, required this.reply});

  final bool requested;
  final ConferenceReply reply;

  /// Asked for on, and the radio's re-read says off: the write did not take.
  bool get keptOff => requested && !reply.on;
}

Uint8List buildConferenceGetFrame() =>
    Uint8List.fromList([cmdOffbandDeviceUi, offbandUiConfGet]);

Uint8List buildConferenceSetFrame({required bool on}) =>
    Uint8List.fromList([cmdOffbandDeviceUi, offbandUiConfSet, on ? 1 : 0]);

/// Parse a `0x24` or `0x25` reply. Null when the frame is not one, is short,
/// or carries an `on` byte other than 0 or 1.
///
/// Trailing bytes are tolerated, so a firmware that later appends a field does
/// not lose the reply it already sends.
ConferenceReply? parseConferenceReply(List<int> frame) {
  if (frame.length < 3) return null;
  if (frame[0] != respCodeOffbandDeviceUi) return null;
  final sub = frame[1];
  if (sub != offbandUiConfGet && sub != offbandUiConfSet) return null;
  if (frame[2] != 0 && frame[2] != 1) return null;
  final on = frame[2] == 1;
  if (sub == offbandUiConfGet) return ConferenceReply(on: on);
  if (frame.length < 6) return null;
  return ConferenceReply(
    on: on,
    counts: ConferenceJoinCounts(
      joined: frame[3],
      already: frame[4],
      skipped: frame[5],
    ),
  );
}

/// The refusal wording for this surface. Reason 1 is the radio saying it has
/// no switch; the rest read as for every other device-UI write.
String describeConferenceError(int code) => code == 0x01
    ? 'This radio has no Queen City Con switch'
    : ButtonConfigError.describe(code);
