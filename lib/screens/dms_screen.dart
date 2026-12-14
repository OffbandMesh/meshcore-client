import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import '../connector/offband_dm_intro.dart';
import '../helpers/snack_bar_builder.dart';
import '../l10n/l10n.dart';
import '../models/contact.dart';
import '../models/message.dart';
import '../utils/app_logger.dart';
import '../utils/dialog_utils.dart';
import '../utils/route_transitions.dart';
import '../widgets/app_bar_title.dart' show AppBarTitle, FitAppBar;
import '../widgets/app_shell.dart';
import '../widgets/top_toast.dart';
import '../widgets/contact_add_feedback.dart';
import '../widgets/sync_progress_overlay.dart';
import 'channels_screen.dart';
import 'chat_screen.dart';
import 'contacts_screen.dart';
import 'map_screen.dart';
import 'settings_screen.dart';

/// The app's conversation list, and the only place a pending message request
/// is visible.
///
/// Before this, the only route into a DM was tapping a node in Contacts, which
/// lists repeaters, room servers and sensors alongside people, and a held
/// introduction surfaced as one more node in Discovered Contacts with nothing
/// saying a message was behind it. Owner, 2026-12-07: *"Having to go to
/// Discovered contacts to find a new introduction is a workflow that's useless
/// to users. How would they know?"* (#1398, Epic #1405)
///
/// Holds Chat contacts with message history only. Not a node list: that is
/// what Contacts is for.
class DmsScreen extends StatelessWidget {
  const DmsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MeshCoreConnector>(
      builder: (context, connector, _) {
        final requests = connector.introRequests;
        final threads = _threads(connector);

        return AppShell(
          isTopLevel: true,
          selectedIndex: 0,
          onDestinationSelected: (index) => _switch(index, context),
          dmsUnreadCount: connector.dmsBadgeCount,
          channelsUnreadCount: connector.getTotalChannelsUnreadCount(),
          // The same confirm-then-disconnect every other top-level screen
          // uses. Popping to the first route instead would not disconnect the
          // radio, and on this screen it pops nothing at all: a quick switch
          // replaces the route, so DMs IS the first route.
          onDisconnect: () => showDisconnectDialog(context, connector),
          onSettings: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SettingsScreen()),
          ),
          appBarBuilder: (context, pinned) => FitAppBar(
            automaticallyImplyLeading: false,
            leading: pinned ? null : AppShell.drawerMenuButton(),
            title: AppBarTitle(context.l10n.nav_dms),
            bottom: const SyncProgressAppBarBottom(),
          ),
          body: (requests.isEmpty && threads.isEmpty)
              ? _Empty()
              : ListView.builder(
                  itemCount: requests.length + threads.length,
                  itemBuilder: (context, i) => i < requests.length
                      ? _RequestRow(request: requests[i])
                      : _ThreadRow(thread: threads[i - requests.length]),
                ),
        );
      },
    );
  }

  /// Chat contacts that have at least one message, newest first.
  ///
  /// Repeaters, room servers and sensors are excluded by type rather than by
  /// whether they happen to have history, so a repeater that once sent a CLI
  /// reply cannot appear here.
  ///
  /// Asks for the last message rather than the conversation: a conversation is
  /// only in memory once its chat has been opened, so building the list from
  /// loaded history showed the user whichever chats they had already visited
  /// and nothing else (#1414).
  static List<_Thread> _threads(MeshCoreConnector connector) {
    final out = <_Thread>[];
    for (final contact in connector.contacts) {
      if (contact.type != advTypeChat) continue;
      // Closed threads keep their history and stay out of the list until the
      // next message in them, or an undo (#1425).
      if (connector.isThreadClosed(contact.publicKeyHex)) continue;
      final last = connector.lastMessageFor(contact);
      if (last == null) continue;
      out.add(
        _Thread(
          contact: contact,
          last: last,
          unread: connector.getUnreadCountForContact(contact),
        ),
      );
    }
    out.sort((a, b) => b.last.timestamp.compareTo(a.last.timestamp));
    return out;
  }

  void _switch(int index, BuildContext context) {
    if (index == 0) return;
    final screen = switch (index) {
      1 => const ContactsScreen(),
      2 => const ChannelsScreen(),
      _ => const MapScreen(),
    };
    Navigator.pushReplacement(context, buildQuickSwitchRoute(screen));
  }
}

class _Thread {
  const _Thread({
    required this.contact,
    required this.last,
    required this.unread,
  });
  final Contact contact;
  final Message last;
  final int unread;
}

/// A sender waiting for the user to accept them.
///
/// **The name is not a verified identity.** A signature proves the key owns
/// the name, not that the name is true, so the key is shown beside it and the
/// copy never says the name was checked. Accepting adds a stranger to the
/// user's contacts and releases their message, so that distinction is the
/// whole point (#645, #751).
class _RequestRow extends StatelessWidget {
  const _RequestRow({required this.request});
  final IntroInboundReport request;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final keyHex = pubKeyToHex(request.publicKey);

    return Container(
      color: colors.primaryContainer,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.person_search_outlined, color: colors.onPrimaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.dms_requestTitle(request.name),
                  // A sender picks its own name, so it is hostile input: 31
                  // bytes of newlines would otherwise grow the card until
                  // Accept and Decline sat below the fold.
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 2),
                // The key, every time. An unverified name on its own is an
                // impersonation surface.
                Text(
                  l10n.dms_requestKey(keyHex.substring(0, 12)),
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'monospace',
                    color: colors.onPrimaryContainer,
                  ),
                ),
                Text(
                  l10n.dms_requestWaiting(request.held),
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    FilledButton(
                      onPressed: () => _accept(context),
                      child: Text(l10n.dms_accept),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () => _decline(context),
                      child: Text(l10n.dms_decline),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Accepting an introduction IS adding the contact: the radio releases the
  /// held message once the sender becomes a contact, and the ordinary ACK goes
  /// back. There is no separate accept command (firmware #2327 section 3b,
  /// K6 and K10).
  ///
  /// Goes through the same share-URI round trip the add-by-key dialog uses, so
  /// an accepted introduction and a scanned QR produce byte-identical state.
  /// One code path, no drift.
  Future<void> _accept(BuildContext context) async {
    final connector = context.read<MeshCoreConnector>();
    final stub = Contact.fromShareUri(
      Contact.buildShareUri(
        publicKeyHex: pubKeyToHex(request.publicKey),
        name: request.name,
        type: advTypeChat,
      ),
    );
    if (stub == null) {
      // Only reachable if the key itself is malformed, which it cannot be:
      // it is 32 raw bytes off the wire. Logged rather than swallowed, so a
      // dead Accept button leaves a trace instead of nothing.
      appLogger.warn(
        'Could not build a contact from an introduction key',
        tag: 'DeviceUI',
      );
      return;
    }
    await addContactWithFeedback(
      context,
      connector,
      stub.name,
      () => connector.addContactByKey(stub),
    );
  }

  void _decline(BuildContext context) {
    context.read<MeshCoreConnector>().declineIntroduction(request.publicKey);
  }
}

class _ThreadRow extends StatelessWidget {
  const _ThreadRow({required this.thread});
  final _Thread thread;

  @override
  Widget build(BuildContext context) {
    final preview = thread.last.isOutgoing
        ? context.l10n.dms_youPrefix(thread.last.text)
        : thread.last.text;

    return ListTile(
      leading: CircleAvatar(child: Text(_initials(thread.contact.name))),
      title: Text(
        thread.contact.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(preview, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (thread.unread > 0) Badge(label: Text('${thread.unread}')),
          // A menu, not a swipe: this was asked for on Windows with a mouse,
          // and a menu works the same under a finger (#1425).
          PopupMenuButton<String>(
            tooltip: context.l10n.dms_threadActions,
            onSelected: (value) {
              if (value == 'close') _close(context);
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'close',
                child: Text(context.l10n.dms_closeThread),
              ),
            ],
          ),
        ],
      ),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ChatScreen(contact: thread.contact)),
      ),
    );
  }

  /// Closes the thread, with an undo.
  ///
  /// No confirm: nothing is deleted. The undo is there because the way back
  /// otherwise is the next message in the thread, which is not something the
  /// user controls (#1425).
  void _close(BuildContext context) {
    final connector = context.read<MeshCoreConnector>();
    final contactKeyHex = thread.contact.publicKeyHex;
    final radioKeyHex = connector.selfPublicKeyHex;
    final l10n = context.l10n;
    unawaited(connector.closeThread(contactKeyHex));
    // The app's own top toast, not a bottom snackbar: every other message in
    // this app arrives at the top, and one of them arriving at the bottom
    // reads as a different app talking.
    showDismissibleSnackBar(
      context,
      content: Row(
        children: [
          Expanded(child: Text(l10n.dms_threadClosed(thread.contact.name))),
          TextButton(
            onPressed: () {
              // The toast's own action has acted, so it goes.
              TopToast.dismissCurrent();
              unawaited(
                // A toast outlives the screen, so the undo says which radio
                // it belongs to rather than writing to whichever is connected
                // now.
                connector.reopenThread(
                  contactKeyHex,
                  onRadioKeyHex: radioKeyHex,
                ),
              );
            },
            child: Text(l10n.dms_threadClosedUndo),
          ),
        ],
      ),
    );
  }

  /// First letters of the first two words, by grapheme.
  ///
  /// `substring(0, 1)` would split a surrogate pair, so a name that starts
  /// with an emoji rendered as a replacement glyph. Mesh names use them.
  static String _initials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+'));
    final first = parts.first.characters.first;
    if (parts.length == 1) return first.toUpperCase();
    return (first + parts[1].characters.first).toUpperCase();
  }
}

class _Empty extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          context.l10n.dms_empty,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}
