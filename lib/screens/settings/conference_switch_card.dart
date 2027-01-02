import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../connector/meshcore_connector.dart';
import '../../connector/offband_conference.dart';
import '../../connector/offband_device_ui.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';

/// The Queen City Con switch in Settings › Experimental (#1466). Shown only
/// when the radio advertises tag `0x0A`; nothing at all otherwise.
class ConferenceSwitchCard extends StatefulWidget {
  const ConferenceSwitchCard({super.key});

  @override
  State<ConferenceSwitchCard> createState() => _ConferenceSwitchCardState();
}

class _ConferenceSwitchCardState extends State<ConferenceSwitchCard> {
  @override
  void initState() {
    super.initState();
    // Read on open: the switch may have been flipped on the radio's own
    // screen since the last visit.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<MeshCoreConnector>().requestConferenceState();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Consumer<MeshCoreConnector>(
      builder: (context, connector, _) {
        if (!connector.supportsConference) return const SizedBox.shrink();
        final on = connector.conferenceOn;
        final error =
            connector.deviceUiErrorSurface == DeviceUiSurface.conference
            ? connector.deviceUiError
            : null;
        final line = error == null
            ? conferenceResultLine(l10n, connector.conferenceLastSet)
            : null;
        return Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.groups_outlined),
                  title: Text(l10n.settings_qccTitle),
                  subtitle: Text(l10n.settings_qccSubtitle),
                  value: on ?? false,
                  onChanged: on == null ? null : connector.setConference,
                ),
                if (error != null)
                  _ResultRow(
                    icon: Icons.error_outline,
                    text: error,
                    color: scheme.error,
                  )
                else if (line != null)
                  _ResultRow(
                    icon: line.warning
                        ? Icons.warning_amber_outlined
                        : Icons.check_circle_outline,
                    text: line.text,
                    color: line.warning ? scheme.error : scheme.primary,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: TextStyle(color: color)),
          ),
        ],
      ),
    );
  }
}

/// The result line under the switch for the last SET, or null when there is
/// nothing to say. A SET that asked for on and read back off returns null: the
/// connector reports that as an error, which the card shows instead.
({String text, bool warning})? conferenceResultLine(
  AppLocalizations l10n,
  ConferenceSetOutcome? outcome,
) {
  if (outcome == null || outcome.keptOff) return null;
  final reply = outcome.reply;
  final counts = reply.counts;
  if (counts == null) return null;
  if (!reply.on) return (text: l10n.settings_qccChannelsKept, warning: false);

  final joined = counts.joined;
  final already = counts.already;
  final skipped = counts.skipped;
  if (joined == 0 && skipped == 0) {
    return (text: l10n.settings_qccAlreadyJoined, warning: false);
  }
  if (already == 0 && skipped == 0) {
    return (text: l10n.settings_qccJoinedChannels(joined), warning: false);
  }
  final parts = [
    l10n.settings_qccJoined(joined),
    if (already > 0) l10n.settings_qccAlreadyHere(already),
    if (skipped > 0) l10n.settings_qccDidntFit(skipped),
  ];
  return (text: parts.join(' · '), warning: skipped > 0);
}
