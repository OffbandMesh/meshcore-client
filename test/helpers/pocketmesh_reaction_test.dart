import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/helpers/pocketmesh_reaction.dart';

void main() {
  group('PocketMeshReaction', () {
    group('computeHash', () {
      test('reproduces the hash from the live capture (GH #378)', () {
        // Captured 2026-07-24: a MeshCore One peer reacted to this message and
        // sent the hash below. If this ever fails, our hash input drifted from
        // theirs and every incoming reaction will silently stop matching.
        expect(
          PocketMeshReaction.computeHash(
            "It's a hash from MeshCore One for emojis. "
            'Looking at how to render better.',
            1784871761,
          ),
          'dyps6yf0',
        );
      });

      test('is stable for the same input', () {
        final a = PocketMeshReaction.computeHash('Hello', 1704067200);
        final b = PocketMeshReaction.computeHash('Hello', 1704067200);
        expect(a, b);
        expect(a.length, 8);
      });

      test('the timestamp is part of the hash', () {
        expect(
          PocketMeshReaction.computeHash('Hello', 1704067200),
          isNot(PocketMeshReaction.computeHash('Hello', 1704067201)),
        );
      });

      test('handles a timestamp past the 32-bit signed boundary', () {
        // 2^31 + 1. A signed 32-bit shift on the web target would misencode it.
        final hash = PocketMeshReaction.computeHash('Hello', 2147483649);
        expect(hash.length, 8);
        expect(hash, isNot(PocketMeshReaction.computeHash('Hello', 1)));
      });

      test('hashes the body, not the sender-prefixed wire text', () {
        const body = 'Test';
        expect(
          PocketMeshReaction.computeHash(body, 1784871761),
          isNot(PocketMeshReaction.computeHash('Someone: $body', 1784871761)),
        );
      });
    });

    group('parse, channel form', () {
      test('parses the exact payload from the live capture', () {
        final parsed = PocketMeshReaction.parse(
          '\u{1F44D}@[Strycher WM\u{1F6F0}\u{FE0F}]\ndyps6yf0',
          isDm: false,
        );

        expect(parsed, isNotNull);
        expect(parsed!.emoji, '\u{1F44D}');
        expect(parsed.targetSenderName, 'Strycher WM\u{1F6F0}\u{FE0F}');
        expect(parsed.targetHash, 'dyps6yf0');
      });

      test('normalises an uppercase hash', () {
        final parsed = PocketMeshReaction.parse(
          '\u{1F44D}@[Node]\nDYPS6YF0',
          isDm: false,
        );
        expect(parsed?.targetHash, 'dyps6yf0');
      });

      test('rejects a missing sender block', () {
        expect(
          PocketMeshReaction.parse('\u{1F44D}\ndyps6yf0', isDm: false),
          isNull,
        );
      });

      test('rejects an unterminated sender block', () {
        expect(
          PocketMeshReaction.parse('\u{1F44D}@[Node\ndyps6yf0', isDm: false),
          isNull,
        );
      });

      test('rejects an empty sender', () {
        expect(
          PocketMeshReaction.parse('\u{1F44D}@[]\ndyps6yf0', isDm: false),
          isNull,
        );
      });

      test('rejects two emoji, which MeshCore One treats as chat', () {
        expect(
          PocketMeshReaction.parse(
            '\u{1F44D}\u{1F44D}@[Node]\ndyps6yf0',
            isDm: false,
          ),
          isNull,
        );
      });
    });

    // MeshCore One 1.4.1+ (their commit 5d63d5fc) sends channel reactions
    // mention-first, with no separator after the `]`. Vectors are real
    // captures from the owner's frame logs, GH #690.
    group('parse, channel form, mention-first (GH #659)', () {
      const captures = [
        (
          wire: '@[Shepherd]\u{1F44D}\nf8pv8797',
          sender: 'Shepherd',
          emoji: '\u{1F44D}',
          targetText: '\u{2615}\u{1F441}\u{2615}',
          targetTs: 1790594378,
        ),
        (
          wire: '@[MilkWeed\u{1FAB4}]\u{2615}\u{FE0F}\n3b028mg2',
          sender: 'MilkWeed\u{1FAB4}',
          emoji: '\u{2615}\u{FE0F}',
          targetText:
              'Coffee \u{2615}\u{FE0F} \u{2615}\u{FE0F} and good morning '
              'from Kettering\u{2757}\u{FE0F}',
          targetTs: 1790594340,
        ),
        (
          wire: '@[Tom]\u{1F44B}\n5zsea456',
          sender: 'Tom',
          emoji: '\u{1F44B}',
          targetText: 'I just went past Tipp City. Hello Tipp City!',
          targetTs: 1790594712,
        ),
      ];

      for (final c in captures) {
        test('parses the capture ${c.wire.split('\n').last}', () {
          final parsed = PocketMeshReaction.parse(c.wire, isDm: false);

          expect(parsed, isNotNull);
          expect(parsed!.emoji, c.emoji);
          expect(parsed.targetSenderName, c.sender);
          expect(
            parsed.targetHash,
            PocketMeshReaction.computeHash(c.targetText, c.targetTs),
            reason: 'the hash must still identify the target message',
          );
        });
      }

      test('accepts an emoji with a variation selector', () {
        final parsed = PocketMeshReaction.parse(
          '@[Shepherd]\u{1F44D}\u{FE0F}\nf8pv8797',
          isDm: false,
        );
        expect(parsed?.emoji, '\u{1F44D}\u{FE0F}');
      });

      test('rejects a mention followed by text', () {
        expect(
          PocketMeshReaction.parse(
            '@[Bob]\u{1F44D} nice one\ndyps6yf0',
            isDm: false,
          ),
          isNull,
        );
      });

      test('rejects a mention followed by two emoji', () {
        expect(
          PocketMeshReaction.parse(
            '@[Bob]\u{1F44D}\u{1F44D}\ndyps6yf0',
            isDm: false,
          ),
          isNull,
        );
      });

      test(
        'rejects a space before the emoji, as the reference parser does',
        () {
          expect(
            PocketMeshReaction.parse('@[Bob] \u{1F44D}\ndyps6yf0', isDm: false),
            isNull,
          );
        },
      );

      test('rejects an empty sender', () {
        expect(
          PocketMeshReaction.parse('@[]\u{1F44D}\ndyps6yf0', isDm: false),
          isNull,
        );
      });

      test('rejects nothing after the mention', () {
        expect(
          PocketMeshReaction.parse('@[Bob]\ndyps6yf0', isDm: false),
          isNull,
        );
      });

      test('rejects an unterminated mention', () {
        expect(
          PocketMeshReaction.parse('@[Bob\u{1F44D}\ndyps6yf0', isDm: false),
          isNull,
        );
      });

      test('an ordinary message that starts with a mention stays chat', () {
        expect(PocketMeshReaction.parse('@[You] hi', isDm: false), isNull);
      });

      test('is rejected in a direct conversation', () {
        expect(
          PocketMeshReaction.parse('@[Tom]\u{1F44B}\n5zsea456', isDm: true),
          isNull,
        );
      });
    });

    group('parse, direct form', () {
      test('parses emoji and hash', () {
        final parsed = PocketMeshReaction.parse(
          '\u{1F44D}\ndyps6yf0',
          isDm: true,
        );

        expect(parsed, isNotNull);
        expect(parsed!.emoji, '\u{1F44D}');
        expect(parsed.targetSenderName, isNull);
        expect(parsed.targetHash, 'dyps6yf0');
      });

      test('rejects the channel form', () {
        expect(
          PocketMeshReaction.parse('\u{1F44D}@[Node]\ndyps6yf0', isDm: true),
          isNull,
        );
      });

      test('rejects two emoji, which MeshCore One treats as chat', () {
        expect(
          PocketMeshReaction.parse('\u{1F44D}\u{1F44D}\ndyps6yf0', isDm: true),
          isNull,
        );
      });
    });

    group('parse rejects ordinary messages', () {
      test('no newline', () {
        expect(
          PocketMeshReaction.parse('\u{1F44D}dyps6yf0', isDm: true),
          isNull,
        );
      });

      test('tail is not 8 characters', () {
        expect(
          PocketMeshReaction.parse('\u{1F44D}\ndyps6yf', isDm: true),
          isNull,
        );
        expect(
          PocketMeshReaction.parse('\u{1F44D}\ndyps6yf00', isDm: true),
          isNull,
        );
      });

      test('tail holds a character outside the alphabet', () {
        expect(
          PocketMeshReaction.parse('\u{1F44D}\ndypsuyf0', isDm: true),
          isNull,
        );
      });

      test('nothing before the newline', () {
        expect(PocketMeshReaction.parse('\ndyps6yf0', isDm: true), isNull);
      });

      test('accepts keycap emoji, which start with a digit, # or *', () {
        // One grapheme of base + U+FE0F + U+20E3. MeshCore One accepts these.
        for (final keycap in [
          '#\u{FE0F}\u{20E3}',
          '*\u{FE0F}\u{20E3}',
          '1\u{FE0F}\u{20E3}',
          '0\u{20E3}',
        ]) {
          expect(
            PocketMeshReaction.parse('$keycap\ndyps6yf0', isDm: true)?.emoji,
            keycap,
            reason: 'should accept $keycap',
          );
        }
        expect(
          PocketMeshReaction.parse(
            '@[Bob]1\u{FE0F}\u{20E3}\ndyps6yf0',
            isDm: false,
          ),
          isNotNull,
        );
      });

      test('a bare digit, # or * is not an emoji', () {
        for (final plain in ['1', '#', '*']) {
          expect(
            PocketMeshReaction.parse('$plain\ndyps6yf0', isDm: true),
            isNull,
            reason: '$plain alone is text',
          );
        }
      });

      test('a sentence starting with an arrow is not a reaction', () {
        // Arrows carry the Unicode Emoji property but are ordinary punctuation.
        // A live capture from this mesh had U+2192 mid-sentence in a normal
        // channel message, so the range is excluded outright.
        expect(
          PocketMeshReaction.parse(
            '\u{2190} Turn left at the fork\ndyps6yf0',
            isDm: true,
          ),
          isNull,
        );
        expect(
          PocketMeshReaction.parse('\u{2192}\ndyps6yf0', isDm: true),
          isNull,
        );
      });

      test('a long run of text after a real emoji is not a reaction', () {
        // The swallow risk the rune cap exists for: without it the whole body
        // would become the reaction "emoji".
        expect(
          PocketMeshReaction.parse(
            '\u{1F44D} thanks, that fixed it for me\ndyps6yf0',
            isDm: true,
          ),
          isNull,
        );
      });

      test('accepts a multi-rune emoji sequence', () {
        // Skin tone modifier, then a ZWJ family sequence.
        expect(
          PocketMeshReaction.parse('\u{1F44D}\u{1F3FD}\ndyps6yf0', isDm: true),
          isNotNull,
        );
        expect(
          PocketMeshReaction.parse(
            '\u{1F468}\u{200D}\u{1F469}\u{200D}\u{1F467}\ndyps6yf0',
            isDm: true,
          ),
          isNotNull,
        );
      });

      test('the leading character is not an emoji', () {
        // The realistic false positive: a two-line message whose last line
        // happens to be eight Crockford characters.
        expect(
          PocketMeshReaction.parse('see below\ndyps6yf0', isDm: true),
          isNull,
        );
        expect(PocketMeshReaction.parse('A\ndyps6yf0', isDm: true), isNull);
      });

      test('our own reaction format is not mistaken for theirs', () {
        expect(PocketMeshReaction.parse('r:3f2a:05', isDm: true), isNull);
      });

      test('accepts the emoji the picker offers as quick reactions', () {
        for (final emoji in [
          '\u{1F44D}',
          '\u{2764}\u{FE0F}',
          '\u{1F602}',
          '\u{1F389}',
          '\u{1F44F}',
          '\u{1F525}',
        ]) {
          expect(
            PocketMeshReaction.parse('$emoji\ndyps6yf0', isDm: true),
            isNotNull,
            reason: 'should accept $emoji',
          );
        }
      });
    });
  });
}
