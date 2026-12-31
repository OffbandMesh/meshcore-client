import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/connector/offband_capability_advert.dart';
import 'package:meshcore_open/connector/offband_channel_notify.dart';
import 'package:meshcore_open/connector/offband_conference.dart';
import 'package:meshcore_open/connector/offband_device_ui.dart';
import 'package:meshcore_open/connector/offband_dm_intro.dart';
import 'package:meshcore_open/connector/offband_screen_settings.dart';
import 'package:meshcore_open/connector/offband_tones.dart';

/// #1093: the mechanical check that was missing when two sessions both built
/// on `0xC5` sub-codes 0x18/0x19.
///
/// Nothing failed when that happened. Both features compiled, both passed
/// their own tests, both reviewed clean, and the collision would only have
/// appeared on the owner's hardware as one feature mis-dispatching in a way
/// that looked like either one being broken. The root cause was that
/// `firmware-base` stopped at 0x0A, so every allocation from 0x0B to 0x19 lived
/// only on unmerged branches and "take the next free pair" was unanswerable
/// from the merged tree.
///
/// That is now fixed at the source: firmware
/// `docs/offband_info_frame_contract.md` §2 requires a number to be merged to
/// `firmware-base` BEFORE a plan using it is approved and before any work
/// begins, and the claims live in a merged header the compiler reads.
///
/// This file is the client half: it fails if the client ever double-books a
/// sub-code, and it fails if the client drifts from the firmware registry.
///
/// THE AUTHORITY for this table is firmware
/// `examples/companion_radio/OffbandConfigProtocol.h`. Transcribed from
/// `28785ebf` on `firmware-base`, the merge of PR
/// OffbandMesh/meshcore-firmware#2000 ("claim the wire numbers for the three
/// offset-87 features"), 2026-11-04.
/// `[verified: 2026-11-04, git show origin/firmware-base:...]`
///
/// When firmware allocates a new code, update this table in the same change
/// that consumes it, and say in the PR which firmware commit you transcribed.
/// Do not "fix" a failure here by editing the expectation to match the code.
void main() {
  /// Every `0xC5` sub-code the firmware registry allocates, with the name the
  /// registry gives it. Codes firmware owns but the client does not implement
  /// are listed too, so a future session cannot take one believing it free.
  const registry = <int, String>{
    0x01: 'SCOPE_GET',
    0x02: 'SCOPE_SET',
    0x03: 'MATRIX_GET',
    0x04: 'MATRIX_SET',
    0x05: 'DISPLAY_GET', // #542, firmware-side only so far
    0x06: 'DISPLAY_SET', // #542, firmware-side only so far
    0x07: 'LED_GET', // #542, firmware-side only so far
    0x08: 'LED_SET', // #542, firmware-side only so far
    0x09: 'SLOT_GET',
    0x0A: 'SLOT_SET',
    0x0B: 'CHTUNE_GET',
    0x0C: 'CHTUNE_SET',
    0x0D: 'GPS_GET',
    0x0E: 'GPS_SET',
    0x0F: 'EVTONE_GET',
    0x10: 'EVTONE_SET',
    0x11: 'TUNE_PLAY',
    0x12: 'SLOT_READ',
    0x13: 'SCREEN_GET',
    0x14: 'TEXT_SET',
    0x15: 'SCROFF_SET',
    0x16: 'TZ_SET',
    0x17: 'BATT_SET',
    0x18: 'CHNOTIFY_GET',
    0x19: 'CHNOTIFY_SET',
    0x1A: 'ROTATION_GET',
    0x1B: 'ROTATION_SET',
    0x1C: 'INFO_GET',
    0x1D: 'CLI_REPLY_CONT', // #2215, firmware-side reservation, not sent yet
    // Single-key DM introductions, reserved by firmware #2432 (PR
    // OffbandMesh/meshcore-firmware#2433) under advert tag 0x09, for client
    // epic #1267. `[verified: 2026-12-02, gh pr diff 2433]`
    0x1E: 'DMINTRO_GET',
    0x1F: 'DMINTRO_SET',
    0x20: 'INTRO_HELD', // radio -> client, unsolicited
    0x21: 'INTRO_REVOKED', // radio -> client, unsolicited
    0x22: 'INTRO_DECLINE',
    // Firmware Epic F task F2 (#2494), merged in PR
    // OffbandMesh/meshcore-firmware#2717 (`4edba8e8`, 2026-12-27). The client
    // claimed it from plan section 3c before the header carried it; it is no
    // longer a claim. `[verified: 2026-12-28, git show origin/firmware-base]`
    0x23: 'INTRO_INBOUND', // radio -> client, unsolicited
    // The Queen City Con switch, firmware #2642 (Epic Y #2632), merged in PR
    // OffbandMesh/meshcore-firmware#2650 (`be98231b`, 2026-12-26), under
    // advert tag 0x0A, for client #1466.
    // `[verified: 2026-12-28, git show origin/firmware-base]`
    0x24: 'CONF_GET',
    0x25: 'CONF_SET',
    // CLAIMED ELSEWHERE, NOT YET MERGED: the MeshTracker X1 alerts plan of
    // record (OffbandMesh/meshcore-firmware#2858, merged) takes 0x26/0x27 for
    // the alert output, and its Epic #2855 has not merged the header lines.
    // The merged header still reads "Next free sub-code: 0x26". If the Epic
    // lands on other numbers, these rows and the client constants move
    // together and this test is what catches it (#1479).
    0x26: 'ALERT_GET',
    0x27: 'ALERT_SET',
    0x7F: 'ERR',
  };

  /// Sub-codes the client uses that firmware has claimed but not yet merged.
  /// Each one is a bet on an allocation; this set is the list of bets.
  const claimedUnmerged = <int>{0x26, 0x27};

  /// What the client actually emits, by constant. Add a row here whenever a
  /// new sub-code constant is introduced anywhere in `lib/connector/`.
  const clientUses = <String, int>{
    'offbandUiScopeGet': offbandUiScopeGet,
    'offbandUiScopeSet': offbandUiScopeSet,
    'offbandUiMatrixGet': offbandUiMatrixGet,
    'offbandUiMatrixSet': offbandUiMatrixSet,
    'offbandUiSlotGet': offbandUiSlotGet,
    'offbandUiSlotSet': offbandUiSlotSet,
    'offbandUiChannelTuneGet': offbandUiChannelTuneGet,
    'offbandUiChannelTuneSet': offbandUiChannelTuneSet,
    'offbandUiGpsGet': offbandUiGpsGet,
    'offbandUiGpsSet': offbandUiGpsSet,
    'offbandUiEventToneGet': offbandUiEventToneGet,
    'offbandUiEventToneSet': offbandUiEventToneSet,
    'offbandUiTunePlay': offbandUiTunePlay,
    'offbandUiSlotRead': offbandUiSlotRead,
    'offbandUiScreenGet': offbandUiScreenGet,
    'offbandUiTextSet': offbandUiTextSet,
    'offbandUiScreenOffSet': offbandUiScreenOffSet,
    'offbandUiTimeZoneSet': offbandUiTimeZoneSet,
    'offbandUiBatterySet': offbandUiBatterySet,
    'offbandUiChannelNotifyGet': offbandUiChannelNotifyGet,
    'offbandUiChannelNotifySet': offbandUiChannelNotifySet,
    'offbandUiInfoGet': offbandUiInfoGet,
    'offbandUiDmIntroGet': offbandUiDmIntroGet,
    'offbandUiDmIntroSet': offbandUiDmIntroSet,
    'offbandUiIntroHeld': offbandUiIntroHeld,
    'offbandUiIntroRevoked': offbandUiIntroRevoked,
    'offbandUiIntroDecline': offbandUiIntroDecline,
    'offbandUiIntroInbound': offbandUiIntroInbound,
    'offbandUiConfGet': offbandUiConfGet,
    'offbandUiConfSet': offbandUiConfSet,
    'offbandUiAlertOutputGet': offbandUiAlertOutputGet,
    'offbandUiAlertOutputSet': offbandUiAlertOutputSet,
    'offbandUiErr': offbandUiErr,
  };

  test('no two client sub-codes share a value', () {
    // THE CHECK THAT WAS MISSING. #523 rotation and #544 channel notify both
    // took 0x18/0x19; had both landed in the client, this would have caught it
    // before any hardware saw it.
    final byValue = <int, List<String>>{};
    clientUses.forEach((name, code) {
      byValue.putIfAbsent(code, () => []).add(name);
    });
    final doubled = byValue.entries.where((e) => e.value.length > 1).toList();

    expect(
      doubled,
      isEmpty,
      reason: doubled
          .map(
            (e) =>
                '0x${e.key.toRadixString(16).padLeft(2, '0')} is claimed by '
                '${e.value.join(" and ")}',
          )
          .join('; '),
    );
  });

  test('every client sub-code is one firmware actually allocates', () {
    // Catches a code invented client-side, which is how a session takes a
    // number firmware has already spent on an unmerged branch.
    clientUses.forEach((name, code) {
      expect(
        registry.containsKey(code),
        isTrue,
        reason:
            '$name uses 0x${code.toRadixString(16).padLeft(2, '0')}, which is '
            'not in the firmware registry. Get it allocated in '
            'OffbandConfigProtocol.h and MERGED before shipping it.',
      );
    });
  });

  test('the client has not drifted from the registry on a shared code', () {
    // Pins the specific pairs most likely to be re-allocated under pressure.
    expect(registry[offbandUiChannelNotifyGet], 'CHNOTIFY_GET');
    expect(registry[offbandUiChannelNotifySet], 'CHNOTIFY_SET');
    expect(registry[offbandUiChannelTuneGet], 'CHTUNE_GET');
    expect(registry[offbandUiChannelTuneSet], 'CHTUNE_SET');
    expect(registry[offbandUiInfoGet], 'INFO_GET');
    expect(registry[offbandUiErr], 'ERR');
  });

  test(
    'rotation owns 0x1A/0x1B and the client never sends it on 0x18/0x19',
    () {
      // The collision, pinned. A rotation SET on 0x18/0x19 against firmware
      // 4e5a6c85 writes a valid channel-notify mode onto channel slot 0, which
      // is Public and undeletable, and both sides report success.
      expect(registry[0x1A], 'ROTATION_GET');
      expect(registry[0x1B], 'ROTATION_SET');
      expect(offbandUiChannelNotifyGet, 0x18);
      expect(offbandUiChannelNotifySet, 0x19);
    },
  );

  test('0x28 is the next free sub-code, with 0x26/0x27 claimed', () {
    // The merged header says "Next free sub-code: 0x26", because the X1
    // alerts Epic has not merged. Its plan of record, which IS merged, claims
    // 0x26/0x27. So the next feature to need a number takes 0x28, and this
    // test is the record of that.
    expect(claimedUnmerged, containsAll(<int>[0x26, 0x27]));
    expect(registry.containsKey(0x28), isFalse);
    expect(clientUses.values.contains(0x28), isFalse);
  });

  test('the Queen City Con switch owns 0x24/0x25, above INTRO_INBOUND', () {
    // 0x23 is the DM-introduction INTRO_INBOUND push, not this feature. A
    // conference frame sent on 0x23 would be read as a waiting sender.
    expect(offbandUiConfGet, 0x24);
    expect(offbandUiConfSet, 0x25);
    expect(registry[offbandUiConfGet], 'CONF_GET');
    expect(registry[offbandUiConfSet], 'CONF_SET');
    expect(registry[offbandUiIntroInbound], 'INTRO_INBOUND');
  });

  test('the alert output sub-codes are the pair the X1 plan claims', () {
    expect(offbandUiAlertOutputGet, 0x26);
    expect(offbandUiAlertOutputSet, 0x27);
    expect(registry[offbandUiAlertOutputGet], 'ALERT_GET');
    expect(registry[offbandUiAlertOutputSet], 'ALERT_SET');
  });

  test('every claimed-unmerged code is one the client actually uses', () {
    // A claim nobody consumes is a number held hostage. If the client stops
    // using one, it comes out of both tables and goes back to being free.
    for (final code in claimedUnmerged) {
      expect(
        clientUses.values,
        contains(code),
        reason: '0x${code.toRadixString(16)} is claimed but unused; release it',
      );
    }
  });

  test('the DM introduction sub-codes are the five firmware reserved', () {
    // Pinned against the reserved block rather than left to the drift check
    // alone: these five were held UNASSIGNED in the client for four days
    // precisely because allocation is merge-ordered, and a later session
    // renumbering them to "tidy" the range would silently re-create the
    // 0x18/0x19 collision in a new place.
    expect(offbandUiDmIntroGet, 0x1E);
    expect(offbandUiDmIntroSet, 0x1F);
    expect(offbandUiIntroHeld, 0x20);
    expect(offbandUiIntroRevoked, 0x21);
    expect(offbandUiIntroDecline, 0x22);
    expect(registry[offbandUiDmIntroGet], 'DMINTRO_GET');
    expect(registry[offbandUiIntroRevoked], 'INTRO_REVOKED');
    // 0x1D belongs to CLI reply continuation. The introduction block starts
    // after it, not on it.
    expect(offbandUiDmIntroGet, isNot(0x1D));
  });

  test('the advert tags match the merged registry', () {
    expect(offbandInfoTagChanNotify, 0x01);
    expect(offbandInfoTagDisplayRotation, 0x02);
    expect(offbandInfoTagAckCapacity, 0x03);
    expect(offbandInfoTagDisplayControl, 0x04);
    expect(offbandInfoTagLedControl, 0x05);
    expect(offbandInfoTagCliLocal, 0x06);
    expect(offbandInfoTagCliRemote, 0x07);
    expect(offbandInfoTagDmIntro, 0x09);
    expect(offbandInfoTagConference, 0x0A);
    // Claimed by the X1 alerts plan, not yet in the merged header (#1479).
    expect(offbandInfoTagAlertOutput, 0x0B);
    expect(offbandInfoTagContinue, 0xFF);
  });

  test('0x0C is the next free advert tag, with 0x0B claimed', () {
    // The merged header: "Next free tag: 0x0B." The X1 alerts plan claims
    // 0x0B. 0x08 is TAG_CLI_REPLY_CONT, reserved firmware-side (#2215) and not
    // consumed by the client, so it is deliberately absent from the tag list
    // below and must not be taken as free.
    const clientTags = <int>[
      offbandInfoTagAlertOutput,
      offbandInfoTagChanNotify,
      offbandInfoTagDisplayRotation,
      offbandInfoTagAckCapacity,
      offbandInfoTagDisplayControl,
      offbandInfoTagLedControl,
      offbandInfoTagCliLocal,
      offbandInfoTagCliRemote,
      offbandInfoTagDmIntro,
      offbandInfoTagConference,
    ];
    expect(clientTags.contains(0x08), isFalse);
    expect(clientTags.contains(0x0C), isFalse);
    expect(clientTags.toSet().length, clientTags.length);
  });

  test('caps2 0x80 is the last capability bit, and no byte 3 follows it', () {
    // Contract §2, permanent: no Offband field is appended to upstream's
    // device-info frame, ever. Capabilities past this bit are advert TAGS.
    //
    // This asserts the bit value only. The real guard that offset 87 is no
    // longer read is behavioural and lives in
    // channel_notify_connector_test.dart group A3, because a constant test
    // cannot prove the absence of a read.
    expect(offbandCap2ChannelNotify, 0x80);
  });
}
