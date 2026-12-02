// Pins #1386: a radio with no location reports 0,0, and every map drew it
// there. The path map's route ran from Ohio to the Gulf of Guinea and its
// header claimed 9753 km. The connector's selfPosition is the only own
// position a map may use, and it is null unless the location is valid.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/screens/channel_message_path_screen.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _PositionedConnector extends MeshCoreConnector {
  _PositionedConnector(this.lat, this.lon);

  final double? lat;
  final double? lon;

  @override
  double? get selfLatitude => lat;

  @override
  double? get selfLongitude => lon;
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  group('selfPosition', () {
    test('0,0 is no position', () {
      expect(_PositionedConnector(0, 0).selfPosition, isNull);
    });

    test('a missing coordinate is no position', () {
      expect(_PositionedConnector(null, -84.5).selfPosition, isNull);
      expect(_PositionedConnector(39.1, null).selfPosition, isNull);
    });

    test('an out-of-range coordinate is no position', () {
      expect(_PositionedConnector(91, -84.5).selfPosition, isNull);
    });

    test('a real location is the position', () {
      expect(
        _PositionedConnector(39.1, -84.5).selfPosition,
        const LatLng(39.1, -84.5),
      );
    });
  });

  group('message route', () {
    const hops = [LatLng(39.4, -84.4), LatLng(39.3, -85.2)];
    const self = LatLng(39.1, -84.5);

    test('with no own position the route is the hops alone', () {
      for (final outgoing in [true, false]) {
        expect(
          messageRoutePoints(
            isOutgoing: outgoing,
            self: null,
            hopPositions: hops,
          ),
          hops,
        );
      }
    });

    test('an outgoing message starts at the own position', () {
      expect(
        messageRoutePoints(isOutgoing: true, self: self, hopPositions: hops),
        [self, ...hops],
      );
    });

    test('an incoming message ends at the own position', () {
      expect(
        messageRoutePoints(isOutgoing: false, self: self, hopPositions: hops),
        [...hops, self],
      );
    });
  });

  // Every map screen and widget must take the own position from selfPosition.
  // Reading the raw coordinates is left to the screens that edit or export
  // them, where 0,0 is a value the user sees rather than a point on a map.
  test('only the location editor and config export read raw coordinates', () {
    const allowed = {
      'lib/screens/settings/location_view.dart',
      'lib/screens/export_config_screen.dart',
    };
    final readers = <String>{};
    for (final dir in ['lib/screens', 'lib/widgets']) {
      for (final entity in Directory(dir).listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final source = entity.readAsStringSync();
        if (source.contains('selfLatitude') ||
            source.contains('selfLongitude')) {
          readers.add(entity.path.replaceAll(r'\', '/'));
        }
      }
    }
    expect(readers, allowed);
  });
}
