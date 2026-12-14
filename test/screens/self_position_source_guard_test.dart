// Pins #1386: every map screen and widget must take the own position from
// MeshCoreConnector.selfPosition, which is null for 0,0. Reading the raw
// coordinates is left to the screens that edit or export them, where 0,0 is a
// value the user sees rather than a point on a map.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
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
