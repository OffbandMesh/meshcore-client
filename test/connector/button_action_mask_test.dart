import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/offband_device_ui.dart';

/// The supported-actions mask, read the way the firmware writes it (#1481).
///
/// Firmware contract (`OffbandConfigProtocol.h`, the `0xC5` block): "bit N set
/// = action N is supported", built in `MyMesh.cpp` as `1 << OFFBAND_UI_ACTION_*`
/// with NONE on bit 0. The masks below are literal bytes, not built from
/// [ButtonAction.mask], so a client that reads the wrong bit cannot agree with
/// itself and pass.
Set<ButtonAction> _offered(int mask) {
  final reply = parseButtonMatrixReply(
    Uint8List.fromList([0xC5, 0x03, mask, 0]),
  );
  return reply!.matrix!.availableActions.toSet();
}

void main() {
  test('a board with GPS and a buzzer offers every action', () {
    // NONE | ADVERT | GPS_TOGGLE | CYCLE_SCOPE | BATTERY_BEEP
    expect(_offered(0x1F), {
      ButtonAction.none,
      ButtonAction.sendAdvert,
      ButtonAction.toggleGps,
      ButtonAction.cycleNotifyScope,
      ButtonAction.batteryBeep,
    });
  });

  test('a buzzer board without GPS never offers Toggle GPS', () {
    // NONE | ADVERT | CYCLE_SCOPE | BATTERY_BEEP
    expect(_offered(0x1B), {
      ButtonAction.none,
      ButtonAction.sendAdvert,
      ButtonAction.cycleNotifyScope,
      ButtonAction.batteryBeep,
    });
  });

  test('a GPS board without a buzzer offers no sound action', () {
    // NONE | ADVERT | GPS_TOGGLE
    expect(_offered(0x07), {
      ButtonAction.none,
      ButtonAction.sendAdvert,
      ButtonAction.toggleGps,
    });
  });

  test('a board with neither offers only Send advert', () {
    // NONE | ADVERT
    expect(_offered(0x03), {ButtonAction.none, ButtonAction.sendAdvert});
  });

  test('each action reads the bit numbered by its own code', () {
    for (final a in ButtonAction.values) {
      expect(a.mask, 1 << a.code, reason: a.label);
    }
  });

  test('Unassigned is offered even when the radio leaves bit 0 clear', () {
    // ADVERT only: clearing a button must not depend on the NONE bit.
    expect(_offered(0x02), {ButtonAction.none, ButtonAction.sendAdvert});
  });
}
