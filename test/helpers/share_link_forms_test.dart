import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/helpers/share_link_forms.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/models/channel.dart';
import 'package:meshcore_open/models/contact.dart';
import 'package:meshcore_open/widgets/qr_code_display.dart';

// #1311: Share and Copy Link emit https://offband.app/add/..., which opens
// Offband; QR codes stay meshcore://, which the stock app scans. Every parser
// reads both.

const _key = '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';
const _secret = '5d25cf40b1f5b4a7eb0cf9703634a948';

void main() {
  group('the two forms', () {
    test('a channel link round-trips through both forms', () {
      for (final name in ['Ops', '#echo', 'a&b', '50% off', 'one+two', 'a b']) {
        final channel = Channel(
          index: 0,
          name: name,
          psk: Channel.parsePskHex(_secret),
        );
        final link = channel.toShareLink();
        expect(link, startsWith('https://offband.app/add/channel#'));
        expect(meshcoreFormOf(link), channel.toShareUri());
        final back = Channel.fromShareUri(link)!;
        expect(back.name, name, reason: link);
        expect(back.pskHex, _secret, reason: link);
      }
    });

    test('a contact link round-trips through both forms', () {
      for (final name in ['Bob', 'Strycher-RK4', 'a&b', 'a b']) {
        final link = Contact.buildShareLink(
          publicKeyHex: _key,
          name: name,
          type: advTypeRepeater,
        );
        expect(link, startsWith('https://offband.app/add/contact#'));
        expect(
          meshcoreFormOf(link),
          Contact.buildShareUri(
            publicKeyHex: _key,
            name: name,
            type: advTypeRepeater,
          ),
        );
        final back = Contact.fromShareUri(link)!;
        expect(back.publicKeyHex, _key);
        expect(back.name, name);
        expect(back.type, advTypeRepeater);
      }
    });

    test('the parsers still read the meshcore:// form', () {
      final channel = Channel(
        index: 0,
        name: 'Ops',
        psk: Channel.parsePskHex(_secret),
      );
      expect(Channel.fromShareUri(channel.toShareUri())?.name, 'Ops');
      expect(Channel.isValidShareUri(channel.toShareUri()), isTrue);
      expect(Channel.isValidShareUri(channel.toShareLink()), isTrue);
      final uri = Contact.buildShareUri(publicKeyHex: _key, name: 'Bob');
      expect(Contact.isValidShareUri(uri), isTrue);
      expect(
        Contact.isValidShareUri(
          Contact.buildShareLink(publicKeyHex: _key, name: 'Bob'),
        ),
        isTrue,
      );
    });

    test('httpsFormOf refuses what is not a share link', () {
      for (final bad in [
        'meshcore://${'ab' * 98}',
        'meshcore://channel/add',
        'https://offband.app/add/channel#name=x',
      ]) {
        expect(() => httpsFormOf(bad), throwsArgumentError, reason: bad);
      }
    });
  });

  testWidgets('the channel QR stays meshcore://, Copy link copies https', (
    tester,
  ) async {
    final channel = Channel(
      index: 0,
      name: '#echo',
      psk: Channel.parsePskHex(_secret),
    );
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: QrCodeShareDialog(
            data: channel.toShareUri(),
            link: channel.toShareLink(),
            linkCopiedMessage: 'Channel link copied',
          ),
        ),
      ),
    );
    expect(
      tester.widget<QrCodeDisplay>(find.byType(QrCodeDisplay)).data,
      channel.toShareUri(),
    );
    await tester.tap(find.text('Copy link'));
    await tester.pump();
    expect(copied, [channel.toShareLink()]);
    expect(find.text('Channel link copied'), findsOneWidget);
  });

  testWidgets('a QR with no link offers no Copy link', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: QrCodeShareDialog(data: '{"x":1}')),
      ),
    );
    expect(find.text('Copy link'), findsNothing);
  });
}
