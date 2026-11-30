import 'dart:convert';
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

  test('Android verifies offband.app/add/ links for Offband (#1309)', () {
    final manifest = _read('android/app/src/main/AndroidManifest.xml');
    final filters = RegExp(
      r'<intent-filter android:autoVerify="true">([\s\S]*?)</intent-filter>',
    ).allMatches(manifest).map((m) => m[1]!).toList();
    expect(filters, hasLength(1), reason: 'one App Links filter');
    final filter = filters.single;
    for (final part in [
      'android.intent.action.VIEW',
      'android.intent.category.DEFAULT',
      'android.intent.category.BROWSABLE',
      'android:scheme="https"',
      'android:host="offband.app"',
      'android:host="dev.offband.app"',
      'android:pathPrefix="/add/"',
    ]) {
      expect(filter, contains(part));
    }
    // A plain http filter would make Android skip verification entirely.
    expect(filter, isNot(contains('android:scheme="http"')));
  });

  test('assetlinks.json names Offband and its signing key (#1309)', () {
    final links = jsonDecode(_read('web/.well-known/assetlinks.json')) as List;
    expect(links, hasLength(1));
    final entry = links.single as Map<String, dynamic>;
    expect(entry['relation'], ['delegate_permission/common.handle_all_urls']);
    final target = entry['target'] as Map<String, dynamic>;
    expect(target['namespace'], 'android_app');
    expect(target['package_name'], 'app.offband.meshcore');
    // The release key's SHA-256, read from a release APK with apksigner.
    // Play App Signing uses the same key, uploaded with PEPK.
    expect(target['sha256_cert_fingerprints'], [
      'E7:DA:8C:D5:BF:22:AC:3E:DA:7C:B9:54:B8:B1:20:A1:'
          '8B:6C:43:82:D1:B6:E6:FD:D2:04:DD:ED:DD:AF:54:88',
    ]);
  });

  test('assetlinks.json is served as JSON (#1309)', () {
    expect(
      _read('web/_headers'),
      matches(
        RegExp(
          r'^/\.well-known/assetlinks\.json\r?\n\s+Content-Type: application/json',
          multiLine: true,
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

  test('iOS claims offband.app links for Offband (#1329)', () {
    final entitlements = _read('ios/Runner/Runner.entitlements');
    final domains = RegExp(
      r'<key>com\.apple\.developer\.associated-domains</key>\s*<array>([\s\S]*?)</array>',
    ).firstMatch(entitlements);
    expect(domains, isNotNull, reason: 'associated-domains entitlement');
    expect(
      RegExp(
        r'<string>([^<]*)</string>',
      ).allMatches(domains![1]!).map((m) => m[1]).toList(),
      ['applinks:offband.app', 'applinks:dev.offband.app'],
    );
    // Debug, Release and Profile of the Runner target. Without the setting,
    // Xcode signs the app with no entitlement and iOS never asks the site.
    expect(
      'CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements;'
          .allMatches(_read('ios/Runner.xcodeproj/project.pbxproj'))
          .length,
      3,
    );
  });

  test('apple-app-site-association names Offband for /add/ (#1329)', () {
    final aasa =
        jsonDecode(_read('web/.well-known/apple-app-site-association'))
            as Map<String, dynamic>;
    final details =
        (aasa['applinks'] as Map<String, dynamic>)['details'] as List;
    expect(details, hasLength(1));
    final entry = details.single as Map<String, dynamic>;
    // Team ID from the App Store profile, and the iOS bundle id, which ends
    // in .ios unlike Android's.
    expect(entry['appIDs'], ['63VU9LBN3A.app.offband.meshcore.ios']);
    expect(entry['components'], [
      {'/': '/add/*'},
    ]);
  });

  test('apple-app-site-association is served as JSON (#1329)', () {
    expect(
      _read('web/_headers'),
      matches(
        RegExp(
          r'^/\.well-known/apple-app-site-association\r?\n\s+Content-Type: application/json',
          multiLine: true,
        ),
      ),
    );
  });

  test('macOS opens meshcore:// links in Offband', () {
    expect(
      _plistDeclaresScheme(_read('macos/Runner/Info.plist'), 'meshcore'),
      isTrue,
    );
  });
}
