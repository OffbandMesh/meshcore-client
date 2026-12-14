import 'package:flutter/material.dart';

import '../connector/meshcore_connector.dart';
import '../l10n/l10n.dart';
import '../models/last_connection.dart';

/// Offers the radio the app last connected to, on any transport (#1421).
class LastRadioCard extends StatelessWidget {
  final LastConnection record;

  /// False while another connection is in progress.
  final bool reconnectEnabled;

  /// The saved USB port is not in today's port list. Reconnect still tries
  /// it, and the USB screen says so and lists what is there.
  final bool portMissing;
  final VoidCallback onReconnect;
  final VoidCallback onForget;

  /// Reconnect when the app opens. Null where the app can't: Bluetooth on the
  /// web connects only to a device the user picks.
  final bool? autoReconnect;
  final ValueChanged<bool>? onAutoReconnectChanged;

  const LastRadioCard({
    super.key,
    required this.record,
    required this.reconnectEnabled,
    required this.portMissing,
    required this.onReconnect,
    required this.onForget,
    this.autoReconnect,
    this.onAutoReconnectChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (icon, detail) = switch (record.transport) {
      MeshCoreTransportType.bluetooth => (
        Icons.bluetooth,
        l10n.connectionChoiceBluetoothLabel,
      ),
      MeshCoreTransportType.tcp => (
        Icons.lan,
        '${l10n.connectionChoiceTcpLabel} ${record.tcpHost}:${record.tcpPort}',
      ),
      MeshCoreTransportType.usb => (
        Icons.usb,
        '${l10n.connectionChoiceUsbLabel} ${record.deviceId}',
      ),
    };

    return Card(
      margin: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.lastRadio_title, style: theme.textTheme.labelMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        record.radioName,
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(detail, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            if (portMissing) ...[
              const SizedBox(height: 8),
              Text(
                l10n.lastRadio_portMissing(record.deviceId ?? ''),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ],
            if (autoReconnect != null)
              CheckboxListTile(
                value: autoReconnect,
                onChanged: onAutoReconnectChanged == null
                    ? null
                    : (value) => onAutoReconnectChanged!(value ?? false),
                title: Text(l10n.lastRadio_autoReconnect),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                dense: true,
              ),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              spacing: 8,
              children: [
                TextButton(
                  onPressed: onForget,
                  child: Text(l10n.lastRadio_forget),
                ),
                FilledButton.icon(
                  onPressed: reconnectEnabled ? onReconnect : null,
                  icon: Icon(icon),
                  label: Text(l10n.lastRadio_reconnect),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
