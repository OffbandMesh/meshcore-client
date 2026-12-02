// #1389: the copy under a DM that was held for an introduction and never
// accepted.
//
// Acceptance criterion: "Each of reasons 1-5 renders its own copy; an unknown
// byte renders none." Two failures this is built to catch:
//
//   - two reasons sharing a string, so a decline reads as an expiry;
//   - a null reason falling through to one of the five, which would have the
//     client's own 24-hour timeout claim the radio said something.

import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/offband_dm_intro.dart';
import 'package:meshcore_open/helpers/intro_reason_text.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/l10n/app_localizations_en.dart';

void main() {
  final l10n = AppLocalizationsEn();

  test('every reason has copy of its own', () {
    final byText = <String, List<String>>{};
    for (final reason in IntroRevokedReason.values) {
      final text = introNotAcceptedText(l10n, reason);
      expect(text.trim(), isNotEmpty, reason: '${reason.name} has no copy');
      byText.putIfAbsent(text, () => []).add(reason.name);
    }

    final shared = byText.entries.where((e) => e.value.length > 1).toList();
    expect(
      shared,
      isEmpty,
      reason: shared
          .map((e) => '${e.value.join(" and ")} share "${e.key}"')
          .join('; '),
    );
  });

  test('a null reason gets the wording that names no cause', () {
    final none = introNotAcceptedText(l10n, null);
    expect(none, l10n.chat_notAccepted);
    for (final reason in IntroRevokedReason.values) {
      expect(
        none,
        isNot(introNotAcceptedText(l10n, reason)),
        reason:
            'the client timing out must not borrow the radio\'s word for '
            '${reason.name}',
      );
    }
  });

  test('each reason maps to the string written for it', () {
    // Pinned individually so a reordering of the enum cannot quietly shuffle
    // the mapping while the distinctness test above still passes.
    expect(
      introNotAcceptedText(l10n, IntroRevokedReason.queueFull),
      l10n.chat_notAcceptedQueueFull,
    );
    expect(
      introNotAcceptedText(l10n, IntroRevokedReason.expired),
      l10n.chat_notAcceptedExpired,
    );
    expect(
      introNotAcceptedText(l10n, IntroRevokedReason.declined),
      l10n.chat_notAcceptedDeclined,
    );
    expect(
      introNotAcceptedText(l10n, IntroRevokedReason.blocked),
      l10n.chat_notAcceptedBlocked,
    );
    expect(
      introNotAcceptedText(l10n, IntroRevokedReason.introductionsOff),
      l10n.chat_notAcceptedIntroductionsOff,
    );
  });

  test('the copy says what happened without naming a cause it cannot know', () {
    // The reasonless line is the one most likely to be "improved" into a
    // claim. It may suggest, it may not assert: the client genuinely cannot
    // tell a refusal from an unread request.
    final none = introNotAcceptedText(l10n, null).toLowerCase();
    expect(none, contains('not accepted'));
    expect(none, contains('may'));
  });

  test(
    'AppLocalizations exposes the keys, so a stale generation is caught',
    () {
      // `app_localizations*.dart` is generated and committed. A change to the
      // ARB without re-running gen-l10n compiles everywhere except here.
      final l10nBase = l10n as AppLocalizations;
      expect(l10nBase.chat_awaitingAcceptance.trim(), isNotEmpty);
      expect(l10nBase.chat_notAcceptedBlocked.trim(), isNotEmpty);
    },
  );
}
