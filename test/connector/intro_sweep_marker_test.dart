import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/offband_device_ui.dart';
import 'package:meshcore_open/connector/offband_dm_intro.dart';

/// #1473, the parser half: which marker an all-zero key carries. These cases
/// name the type this change adds, so they cannot compile against the base
/// code; the behaviour they protect is covered by `intro_sweep_start_test.dart`,
/// which does compile there and fails there.
///
/// Every `0x23` sweep opens with a start marker, an all-zero key with
/// `held` 0xFF. The client read any all-zero key as the END marker, so the
/// frame that announces the sweep dropped every request the sweep was about
/// to re-offer, and announced each one again as new.
///
/// Firmware is the authority: `kInboundStartHeld = 0xFF` in
/// `src/helpers/IntroOffer.h`, emitted by `encodeInboundStart`, and the
/// sequence is documented in `OffbandConfigProtocol.h`
/// (OffbandMesh/meshcore-firmware#2495, commit 38fff65b).
void main() {
  List<int> inbound(int fill, String name, {int held = 1}) => [
    respCodeOffbandDeviceUi,
    offbandUiIntroInbound,
    ...List<int>.filled(32, fill),
    held,
    name.length,
    ...name.codeUnits,
  ];

  List<int> marker(int held) => [
    respCodeOffbandDeviceUi,
    offbandUiIntroInbound,
    ...List<int>.filled(32, 0x00),
    held,
    0,
  ];

  List<int> sweepStart() => marker(introInboundStartHeld);
  List<int> sweepEnd() => marker(0x00);

  group('reading the markers apart', () {
    test('held 0xFF on an all-zero key is the start of a sweep', () {
      expect(parseIntroInbound(sweepStart()), isA<IntroInboundSweepStart>());
    });

    test('held 0 on an all-zero key is still the end of a sweep', () {
      expect(parseIntroInbound(sweepEnd()), isA<IntroInboundSweepEnd>());
    });

    test('an all-zero key with any other held is refused, not guessed', () {
      // Neither marker, and not a sender either: a zero key is nobody. Reading
      // it as the end would wipe the list on a frame we do not understand,
      // which is exactly the failure this issue is about.
      expect(parseIntroInbound(marker(0x01)), isNull);
      expect(parseIntroInbound(marker(0x7F)), isNull);
    });

    test('a real sender is unaffected', () {
      final parsed = parseIntroInbound(inbound(0x11, 'Alice'));
      expect(parsed, isA<IntroInboundSender>());
      expect((parsed! as IntroInboundSender).report.name, 'Alice');
    });

    test('a marker is still a marker when it carries a stray name_len', () {
      // Tolerated on purpose, as the 0x20 report's trailing bytes are: the
      // name field of a marker is not read, and a firmware that one day
      // appends a field should not have its sweep stop being understood.
      final start = marker(introInboundStartHeld)..[35] = 3;
      expect(
        parseIntroInbound([...start, 1, 2, 3]),
        isA<IntroInboundSweepStart>(),
      );
    });
  });
}
