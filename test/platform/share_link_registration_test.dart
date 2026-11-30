import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// #1291: the OS only hands a meshcore:// link to Offband if the app declares
// the scheme. Before this, none of the platforms did, so a tapped link went
// nowhere. Flutter's own deep-link routing must also be off where app_links
// needs it, or Flutter treats "channel/add" as a screen to navigate to.

String _read(String path) => File(path).readAsStringSync();

/// The `<intent-filter>` blocks in the Android manifest.
Iterable<String> _intentFilters(String manifest) => RegExp(
  r'<intent-filter>([\s\S]*?)</intent-filter>',
).allMatches(manifest).map((m) => m[1]!);

/// True if a `CFBundleURLSchemes` array in [plist] lists [scheme].
bool _plistDeclaresScheme(String plist, String scheme) => RegExp(
  r'<key>CFBundleURLSchemes</key>\s*<array>[\s\S]*?<string>' +
      RegExp.escape(scheme) +
      r'</string>[\s\S]*?</array>',
).hasMatch(plist);

void main() {
  test('Android opens meshcore:// links in Offband', () {
    final manifest = _read('android/app/src/main/AndroidManifest.xml');
    final filter = _intentFilters(
      manifest,
    ).where((f) => f.contains('android:scheme="meshcore"'));
    expect(filter, hasLength(1), reason: 'one meshcore intent filter');
    expect(filter.single, contains('android.intent.action.VIEW'));
    expect(filter.single, contains('android.intent.category.BROWSABLE'));
    expect(filter.single, contains('android.intent.category.DEFAULT'));
    expect(
      manifest,
      matches(
        RegExp(
          r'android:name="flutter_deeplinking_enabled"\s+android:value="false"',
        ),
      ),
    );
  });

  test('iOS opens meshcore:// links in Offband', () {
    final plist = _read('ios/Runner/Info.plist');
    expect(_plistDeclaresScheme(plist, 'meshcore'), isTrue);
    expect(
      plist,
      matches(RegExp(r'<key>FlutterDeepLinkingEnabled</key>\s*<false/>')),
    );
  });

  test('macOS opens meshcore:// links in Offband', () {
    expect(
      _plistDeclaresScheme(_read('macos/Runner/Info.plist'), 'meshcore'),
      isTrue,
    );
  });
}
