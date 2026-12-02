// #1388/#1389, epic #1267: the wire half of single-key DM introductions.
//
// Every number here is transcribed from firmware
// `examples/companion_radio/OffbandConfigProtocol.h` as reserved by
// OffbandMesh/meshcore-firmware#2432 (PR #2433), under advert tag 0x09.
// `[verified: 2026-12-02, gh pr diff 2433]`
//
//   DMINTRO_GET    [0xC5][0x1E]                    -> [0xC5][0x1E][mode][signal]
//   DMINTRO_SET    [0xC5][0x1F][mode][signal]      -> echo
//   INTRO_HELD     [0xC5][0x20][ack:4 LE]
//   INTRO_REVOKED  [0xC5][0x21][ack:4 LE][reason]
//   INTRO_DECLINE  [0xC5][0x22][pubkey:32]         -> echo
//
// These sub-codes were held null in the client until that PR merged, because
// allocation is merge-ordered: #1990 and #606 each took 0x18/0x19 from a plan
// draft and collided, silently, on the owner's hardware.

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/offband_device_ui.dart';
import 'package:meshcore_open/connector/offband_dm_intro.dart';

void main() {
  group('frames the client builds', () {
    test('the GET carries zero payload', () {
      expect(buildDmIntroGetFrame(), [0xC5, 0x1E]);
    });

    test('the SET carries mode then signal, in that order', () {
      // Order matters and is not symmetric: a transposed pair would write a
      // mode of 1 (ask) while asking for signal 1, which reads as success.
      expect(buildDmIntroSetFrame(mode: DmIntroMode.auto, signal: true), [
        0xC5,
        0x1F,
        0x02,
        0x01,
      ]);
      expect(buildDmIntroSetFrame(mode: DmIntroMode.off, signal: false), [
        0xC5,
        0x1F,
        0x00,
        0x00,
      ]);
    });

    test('the mode bytes are firmware values, not Dart enum indices', () {
      expect(DmIntroMode.off.stored, 0x00);
      expect(DmIntroMode.ask.stored, 0x01);
      expect(DmIntroMode.auto.stored, 0x02);
    });

    test('the decline frame carries the whole 32-byte key', () {
      final key = Uint8List.fromList(List<int>.generate(32, (i) => i + 1));
      final frame = buildIntroDeclineFrame(key);
      expect(frame.length, 34);
      expect(frame[0], 0xC5);
      expect(frame[1], 0x22);
      expect(frame.sublist(2), key);
    });

    test('a key that is not 32 bytes is refused before sending', () {
      // Refused here rather than truncated or padded: a short key would be
      // read by the radio as some other contact's prefix.
      expect(() => buildIntroDeclineFrame(Uint8List(31)), throwsArgumentError);
      expect(() => buildIntroDeclineFrame(Uint8List(33)), throwsArgumentError);
    });
  });

  group('the settings reply', () {
    test('a GET reply reports both values', () {
      final s = parseDmIntroSettingsReply([0xC5, 0x1E, 0x01, 0x01]);
      expect(s!.mode, DmIntroMode.ask);
      expect(s.signalEnabled, isTrue);
    });

    test('a SET echo parses the same way', () {
      final s = parseDmIntroSettingsReply([0xC5, 0x1F, 0x02, 0x00]);
      expect(s!.mode, DmIntroMode.auto);
      expect(s.signalEnabled, isFalse);
    });

    test('a mode byte this build does not know yields null, not a guess', () {
      // A firmware that grows a fourth mode must not have it read as one of
      // ours. Dropping the record is the safe reading: the capability stays
      // visible and the opt-in simply does not fire.
      expect(parseDmIntroSettingsReply([0xC5, 0x1E, 0x03, 0x01]), isNull);
      expect(parseDmIntroSettingsReply([0xC5, 0x1E, 0xFF, 0x01]), isNull);
    });

    test('a signal byte outside 0 or 1 yields null', () {
      expect(parseDmIntroSettingsReply([0xC5, 0x1E, 0x01, 0x02]), isNull);
    });

    test('a short frame yields null', () {
      expect(parseDmIntroSettingsReply([0xC5, 0x1E, 0x01]), isNull);
      expect(parseDmIntroSettingsReply([0xC5]), isNull);
    });

    test('another sub-code is not read as these settings', () {
      // 0x18/0x19 is the collision that produced the registry guard. A
      // channel-notify reply must never parse here.
      expect(parseDmIntroSettingsReply([0xC5, 0x18, 0x00, 0x01]), isNull);
      expect(parseDmIntroSettingsReply([0xC5, 0x1D, 0x01, 0x01]), isNull);
    });

    test('a frame that is not a 0xC5 reply at all yields null', () {
      expect(parseDmIntroSettingsReply([0x0D, 0x1E, 0x01, 0x01]), isNull);
    });
  });

  group('the held report', () {
    test('the ack hash is read little-endian', () {
      // Same convention as RESP_CODE_SENT's readUInt32LE, because it is the
      // same value. Reading it big-endian would produce a hash that matches
      // nothing, and the message would sit on the normal retry path.
      expect(
        parseIntroHeldReply([0xC5, 0x20, 0x78, 0x56, 0x34, 0x12]),
        0x12345678,
      );
    });

    test('a hash with the high bit set does not come back negative', () {
      expect(
        parseIntroHeldReply([0xC5, 0x20, 0xFF, 0xFF, 0xFF, 0xFF]),
        0xFFFFFFFF,
      );
    });

    test('an all-zero ack hash is a value, not an absence', () {
      // Zero is a legal hash. Returning null for it would silently drop one
      // send in four billion, which is exactly the kind of bug that is never
      // reproduced.
      expect(parseIntroHeldReply([0xC5, 0x20, 0, 0, 0, 0]), 0);
    });

    test('a frame too short to carry the ack yields null', () {
      expect(parseIntroHeldReply([0xC5, 0x20, 0x01, 0x02, 0x03]), isNull);
    });

    test('trailing bytes are ignored rather than rejected', () {
      // A firmware that later appends a field must not lose the report it
      // already sends.
      expect(
        parseIntroHeldReply([0xC5, 0x20, 0x01, 0x00, 0x00, 0x00, 0x99]),
        1,
      );
    });

    test('the revoked sub-code is not read as a held report', () {
      expect(
        parseIntroHeldReply([0xC5, 0x21, 0x01, 0x00, 0x00, 0x00, 0x03]),
        isNull,
      );
    });
  });

  group('the revoked report', () {
    test('it carries the ack hash and a known reason', () {
      final r = parseIntroRevokedReply([
        0xC5,
        0x21,
        0x78,
        0x56,
        0x34,
        0x12,
        0x03,
      ]);
      expect(r!.ackHash, 0x12345678);
      expect(r.reason, IntroRevokedReason.declined);
      expect(r.rawReason, 0x03);
    });

    test('all five reserved reasons map to their wire values', () {
      expect(IntroRevokedReason.queueFull.stored, 1);
      expect(IntroRevokedReason.expired.stored, 2);
      expect(IntroRevokedReason.declined.stored, 3);
      expect(IntroRevokedReason.blocked.stored, 4);
      expect(IntroRevokedReason.introductionsOff.stored, 5);
    });

    test('an unknown reason is KEPT, with a null reason and the raw byte', () {
      // The hold has ended either way. Dropping the frame would leave the
      // message claiming to be waiting until the 24-hour bound expired, which
      // is the failure #1389 exists to prevent.
      final r = parseIntroRevokedReply([
        0xC5,
        0x21,
        0x01,
        0x00,
        0x00,
        0x00,
        0x63,
      ]);
      expect(r, isNotNull);
      expect(r!.reason, isNull);
      expect(r.rawReason, 0x63);
      expect(r.toString(), contains('unknown(0x63)'));
    });

    test('reason 0 is not a reason', () {
      final r = parseIntroRevokedReply([0xC5, 0x21, 0, 0, 0, 0, 0]);
      expect(r!.reason, isNull);
      expect(r.rawReason, 0);
    });

    test('a frame missing the reason byte yields null', () {
      expect(
        parseIntroRevokedReply([0xC5, 0x21, 0x01, 0x00, 0x00, 0x00]),
        isNull,
      );
    });
  });

  group('the decline echo', () {
    test('it reports the key the radio echoed', () {
      final key = Uint8List.fromList(List<int>.filled(32, 0x7A));
      final echoed = parseIntroDeclineReply([0xC5, 0x22, ...key]);
      expect(echoed, key);
    });

    test('a truncated key yields null rather than a short key', () {
      expect(
        parseIntroDeclineReply([0xC5, 0x22, ...List<int>.filled(31, 0)]),
        isNull,
      );
    });
  });

  group('the capability tag', () {
    test('it is the reserved tag, and not a caps-byte bit', () {
      // Caps byte 2 is full and contract §2 forbids a byte 3, so new
      // capabilities are advert tags. Nothing here may be read from
      // device-info offsets.
      expect(offbandInfoTagDmIntro, 0x09);
    });

    test('the command byte is the shared 0xC5, not a new command', () {
      expect(buildDmIntroGetFrame()[0], cmdOffbandDeviceUi);
      expect(buildIntroDeclineFrame(Uint8List(32))[0], cmdOffbandDeviceUi);
    });
  });
}
