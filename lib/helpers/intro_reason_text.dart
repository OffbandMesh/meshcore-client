import '../connector/offband_dm_intro.dart';
import '../l10n/app_localizations.dart';

/// The line shown under a DM that was held for an introduction and never
/// accepted (#1389).
///
/// A null [reason] renders the reasonless wording on purpose: either the radio
/// did not say, because the client's own 24-hour bound resolved the message,
/// or it said something this build does not know. Neither is a licence to name
/// a cause -- the client cannot tell a refusal from a phone left in a pocket.
///
/// Top-level and taking [l10n] rather than a `BuildContext` so the mapping can
/// be tested as a mapping, without pumping a chat screen.
String introNotAcceptedText(
  AppLocalizations l10n,
  IntroRevokedReason? reason,
) => switch (reason) {
  null => l10n.chat_notAccepted,
  IntroRevokedReason.queueFull => l10n.chat_notAcceptedQueueFull,
  IntroRevokedReason.expired => l10n.chat_notAcceptedExpired,
  IntroRevokedReason.declined => l10n.chat_notAcceptedDeclined,
  IntroRevokedReason.blocked => l10n.chat_notAcceptedBlocked,
  IntroRevokedReason.introductionsOff => l10n.chat_notAcceptedIntroductionsOff,
};
