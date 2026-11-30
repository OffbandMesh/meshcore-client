import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../l10n/l10n.dart';
import '../models/channel.dart';
import 'channel_slot_ui.dart';
import 'snack_bar_builder.dart';

enum SharedChannelAdd { added, alreadyExists, cancelled, refused }

/// Asks the user to confirm adding a shared [channel], then writes it.
///
/// Every way a shared channel arrives goes through here: a scanned QR, a
/// tapped link, a link handed over by the OS (#1289). The slot is chosen
/// after the user confirms, never before: a channel sync during the dialog
/// could otherwise leave it pointing at an occupied slot (#1021).
///
/// A refusal has already been explained to the user when this returns
/// [SharedChannelAdd.refused], so the caller should not show anything over
/// it.
Future<SharedChannelAdd> confirmAndAddSharedChannel(
  BuildContext context,
  Channel channel,
) async {
  final connector = context.read<MeshCoreConnector>();
  if (connector.channels.any((c) => c.pskHex == channel.pskHex)) {
    showDismissibleSnackBar(
      context,
      content: Text(context.l10n.channels_qrExists(channel.name)),
    );
    return SharedChannelAdd.alreadyExists;
  }
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(dialogContext.l10n.channels_addChannel),
      content: Text(dialogContext.l10n.channels_qrAddConfirm(channel.name)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(dialogContext.l10n.common_cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(dialogContext.l10n.common_add),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return SharedChannelAdd.cancelled;
  final slot = allocateChannelSlotOrExplain(
    context,
    connector,
    psk: channel.psk,
  );
  if (slot == null) return SharedChannelAdd.refused;
  final result = await connector.setChannel(slot, channel.name, channel.psk);
  if (!context.mounted) return SharedChannelAdd.refused;
  if (explainUnconfirmedChannelWrite(context, result)) {
    return SharedChannelAdd.refused;
  }
  showDismissibleSnackBar(
    context,
    content: Text(context.l10n.channels_qrAdded(channel.name)),
    backgroundColor: Colors.green,
  );
  return SharedChannelAdd.added;
}
