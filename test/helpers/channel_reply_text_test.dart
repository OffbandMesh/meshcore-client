import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/helpers/channel_reply_text.dart';
import 'package:meshcore_open/models/app_settings.dart';

int _bytes(String text) => utf8.encode(text).length;

void main() {
  group('buildChannelReplyText (#1488)', () {
    test('route only keeps the Reply with route wire text', () {
      expect(
        buildChannelReplyText(
          senderName: 'Orr',
          routeLead: '3 hops · via ',
          path: 'ab,cd,ef',
          maxBytes: 150,
          encodedLength: _bytes,
        ),
        '@[Orr] ↩ 3 hops · via ab,cd,ef',
      );
    });

    test('location only', () {
      expect(
        buildChannelReplyText(
          senderName: 'Orr',
          location: 'Florence, KY',
          maxBytes: 150,
          encodedLength: _bytes,
        ),
        '@[Orr] ↩ 📍 Florence, KY',
      );
    });

    test('route and location puts the location before the route', () {
      expect(
        buildChannelReplyText(
          senderName: 'Orr',
          location: 'Florence, KY',
          routeLead: '2 hops · via ',
          path: 'ab,cd',
          maxBytes: 150,
          encodedLength: _bytes,
        ),
        '@[Orr] ↩ 📍 Florence, KY · 2 hops · via ab,cd',
      );
    });

    test('a long reply trims the path and never the location', () {
      final path = List.generate(40, (i) => 'a$i').join(',');
      const maxBytes = 80;
      final text = buildChannelReplyText(
        senderName: 'Orr',
        location: 'Florence, KY',
        routeLead: '40 hops · via ',
        path: path,
        maxBytes: maxBytes,
        encodedLength: _bytes,
      )!;
      expect(_bytes(text), lessThanOrEqualTo(maxBytes));
      expect(text, startsWith('@[Orr] ↩ 📍 Florence, KY · 40 hops · via a0,'));
      expect(text, endsWith('…'));
    });

    test('measures with the encoder it is given', () {
      // An encoder that doubles every character stands in for Cyr2Lat growth.
      final text = buildChannelReplyText(
        senderName: 'Orr',
        routeLead: '1 hop · via ',
        path: 'abcdefghij',
        maxBytes: 60,
        encodedLength: (t) => _bytes(t) * 2,
      )!;
      expect(_bytes(text) * 2, lessThanOrEqualTo(60));
      expect(text, endsWith('…'));
    });

    test('trimming never splits a surrogate pair', () {
      final text = buildChannelReplyText(
        senderName: 'Orr',
        routeLead: '1 hop · via ',
        path: '📡📡📡📡📡📡',
        maxBytes: 30,
        encodedLength: _bytes,
      )!;
      // A split pair leaves a lone surrogate, which goes out as U+FFFD.
      expect(_bytes(text), lessThanOrEqualTo(30));
      expect(text.runes.where((r) => r >= 0xD800 && r <= 0xDFFF), isEmpty);
    });

    test('returns null when even the reply without a path does not fit', () {
      expect(
        buildChannelReplyText(
          senderName: 'Orr',
          location: 'Florence, KY',
          routeLead: '2 hops · via ',
          path: 'ab,cd',
          maxBytes: 20,
          encodedLength: _bytes,
        ),
        isNull,
      );
    });

    test('the longest location fits beside the longest names', () {
      final longestName = 'N' * 32;
      final longestLocation = 'L' * homeLocationMaxBytes;
      final text = buildChannelReplyText(
        senderName: longestName,
        location: longestLocation,
        routeLead: '63 hops · via ',
        path: 'ab,cd',
        maxBytes: maxChannelMessageBytes(longestName),
        encodedLength: _bytes,
      );
      expect(text, isNotNull);
      expect(text, contains('📍 $longestLocation · 63 hops · via '));
    });
  });

  group('AppSettings.homeLocation (#1488)', () {
    test('defaults to empty and survives a JSON round trip', () {
      expect(AppSettings().homeLocation, '');
      final saved = AppSettings().copyWith(homeLocation: 'Florence, KY');
      expect(AppSettings.fromJson(saved.toJson()).homeLocation, 'Florence, KY');
    });

    test('a settings file from before #1488 reads as not set', () {
      expect(AppSettings.fromJson(const {}).homeLocation, '');
    });
  });
}
