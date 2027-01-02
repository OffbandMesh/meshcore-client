import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/offband_conference.dart';

/// #1466: the Queen City Con switch frames, against firmware
/// `helpers/ConferenceFrames.h` on `firmware-base` (PR #2650).
void main() {
  group('builders', () {
    test('GET is two bytes', () {
      expect(buildConferenceGetFrame(), [0xC5, 0x24]);
    });

    test('SET carries 1 for on and 0 for off', () {
      expect(buildConferenceSetFrame(on: true), [0xC5, 0x25, 1]);
      expect(buildConferenceSetFrame(on: false), [0xC5, 0x25, 0]);
    });
  });

  group('parseConferenceReply', () {
    test('GET reply reads the stored switch, with no counts', () {
      final on = parseConferenceReply([0xC5, 0x24, 1])!;
      expect(on.on, isTrue);
      expect(on.isSet, isFalse);
      expect(parseConferenceReply([0xC5, 0x24, 0])!.on, isFalse);
    });

    test('SET reply reads the re-read switch and all three counts', () {
      final r = parseConferenceReply([0xC5, 0x25, 1, 3, 2, 1])!;
      expect(r.on, isTrue);
      expect(r.isSet, isTrue);
      expect(r.counts!.joined, 3);
      expect(r.counts!.already, 2);
      expect(r.counts!.skipped, 1);
    });

    test('a SET reply that says off is read as off, whatever was asked', () {
      // The radio's re-read wins: a write that did not take reports 0 here.
      final r = parseConferenceReply([0xC5, 0x25, 0, 0, 0, 0])!;
      expect(r.on, isFalse);
      expect(r.counts!.joined, 0);
    });

    test('short frames are refused', () {
      expect(parseConferenceReply([0xC5, 0x24]), isNull);
      expect(parseConferenceReply([0xC5, 0x25, 1, 3, 2]), isNull);
    });

    test('an on byte above 1 is refused, not coerced', () {
      expect(parseConferenceReply([0xC5, 0x24, 2]), isNull);
      expect(parseConferenceReply([0xC5, 0x25, 0xFF, 0, 0, 0]), isNull);
    });

    test('trailing bytes are tolerated', () {
      expect(parseConferenceReply([0xC5, 0x24, 1, 9])!.on, isTrue);
      expect(
        parseConferenceReply([0xC5, 0x25, 1, 1, 0, 0, 9])!.counts!.joined,
        1,
      );
    });

    test('other sub-codes are not conference replies', () {
      // 0x23 is the DM-introduction INTRO_INBOUND push.
      expect(parseConferenceReply([0xC5, 0x23, 1, 0, 0, 0]), isNull);
      expect(parseConferenceReply([0xC5, 0x7F, 1]), isNull);
      expect(parseConferenceReply([0xC6, 0x24, 1]), isNull);
    });
  });

  test('refusal wording: reason 1 names the missing switch', () {
    expect(
      describeConferenceError(1),
      'This radio has no Queen City Con switch',
    );
    expect(describeConferenceError(5), 'The radio could not read the request');
  });
}
