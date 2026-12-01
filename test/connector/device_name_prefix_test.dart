import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_uuids.dart';

/// #570: the scanner filters non-radio BLE devices (paired watches, PCs) out
/// of the list by name prefix, because systemDevices and the Windows scan
/// carry no usable service filter. These cases pin the prefix set and the
/// matcher's exact-prefix (not substring) behavior.
void main() {
  group('MeshCoreUuids.matchesDeviceNamePrefix (#570)', () {
    test('accepts known radio name prefixes', () {
      const radios = [
        'MeshCore-WSMJ898',
        'Offband-MC-Strycher-R1W',
        'Whisper-abcd',
        'WisCore-1234',
        'Seeed XIAO',
        'Lilygo T-Beam',
        'HT-n5262',
        'LowMesh_MC_01',
        'NRF52-DK',
      ];
      for (final name in radios) {
        expect(
          MeshCoreUuids.matchesDeviceNamePrefix(name),
          isTrue,
          reason: '$name should be recognized as a radio',
        );
      }
    });

    test('rejects non-radio device names', () {
      const notRadios = [
        'Galaxy Watch6',
        "Ben's MacBook Pro",
        'Pixel Buds',
        'Unknown Device',
        '', // empty cached name
        'nimble', // stale cached name seen in #189
      ];
      for (final name in notRadios) {
        expect(
          MeshCoreUuids.matchesDeviceNamePrefix(name),
          isFalse,
          reason: '$name should not be recognized as a radio',
        );
      }
    });

    test('matches on prefix, not substring', () {
      // A name that merely contains a prefix mid-string is not a radio.
      expect(
        MeshCoreUuids.matchesDeviceNamePrefix('My MeshCore-ish toy'),
        isFalse,
      );
    });

    test('is case-insensitive', () {
      expect(MeshCoreUuids.matchesDeviceNamePrefix('meshcore-abcd'), isTrue);
      expect(MeshCoreUuids.matchesDeviceNamePrefix('OFFBAND-1234'), isTrue);
      expect(MeshCoreUuids.matchesDeviceNamePrefix('seeed xiao'), isTrue);
    });

    test('Offband- is included (its own radios must not be filtered out)', () {
      expect(MeshCoreUuids.deviceNamePrefixes, contains('Offband-'));
    });
  });
}
