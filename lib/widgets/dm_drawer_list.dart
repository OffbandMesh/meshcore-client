import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../l10n/l10n.dart';
import '../models/contact.dart';
import '../models/dm_thread.dart';
import 'unread_badge.dart';

/// Conversation list rendered inside the side panel.
///
/// The twin of [ChannelDrawerList]: a channel chat lets you jump to another
/// channel without backing out, and a DM now does the same (#1464). Newest
/// first, the same order and the same closed-thread rule as the DMs list, so
/// the panel and the list never disagree about what exists.
///
/// [currentContactKeyHex] highlights the conversation you are reading, and is
/// null on the DMs list itself, where no conversation is open.
class DmDrawerList extends StatelessWidget {
  final String? currentContactKeyHex;
  final ValueChanged<Contact> onContactSelected;

  const DmDrawerList({
    super.key,
    required this.onContactSelected,
    this.currentContactKeyHex,
  });

  @override
  Widget build(BuildContext context) {
    // watch, for the same reason ChannelDrawerList does: the contact list is
    // rebuilt per call, so select would fire on every notification anyway,
    // and each tile narrows its own unread count.
    final threads = dmThreadsFor(context.watch<MeshCoreConnector>());

    if (threads.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            context.l10n.dms_empty,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: threads.length,
      itemBuilder: (context, i) {
        final thread = threads[i];
        return _DmDrawerTile(
          thread: thread,
          selected: thread.contact.publicKeyHex == currentContactKeyHex,
          onTap: () => onContactSelected(thread.contact),
        );
      },
    );
  }
}

class _DmDrawerTile extends StatelessWidget {
  final DmThread thread;
  final bool selected;
  final VoidCallback onTap;

  const _DmDrawerTile({
    required this.thread,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // No select here: the thread already carries the count, read once while
    // the list was built, and asking again per tile queried every contact's
    // unread a second time on every build.
    final unread = thread.unread;
    final theme = Theme.of(context);

    return ListTile(
      dense: true,
      selected: selected,
      selectedTileColor: theme.colorScheme.secondaryContainer,
      leading: const Icon(Icons.person_outline, size: 20),
      title: Text(
        thread.contact.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: unread > 0 ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      trailing: unread > 0 ? UnreadBadge(count: unread) : null,
      onTap: () {
        // Closed from here, not by the caller: this context is inside the
        // Drawer, while a screen's State context sits above the Scaffold and
        // would never resolve it. A pinned panel has no drawer to close.
        final scaffold = Scaffold.maybeOf(context);
        if (scaffold?.isDrawerOpen ?? false) {
          scaffold!.closeDrawer();
        }
        onTap();
      },
    );
  }
}
