import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import 'contact.dart';
import 'message.dart';

/// One direct conversation, as the DMs list and the side panel show it.
class DmThread {
  const DmThread({
    required this.contact,
    required this.last,
    required this.unread,
  });

  final Contact contact;
  final Message last;
  final int unread;
}

/// Every open direct conversation, newest first.
///
/// Shared rather than copied: the DMs list and the panel inside a chat show
/// the same conversations, and the rule about closed threads (#1425) has to
/// mean the same thing in both. A thread that was closed stays out until its
/// next message or an undo.
List<DmThread> dmThreadsFor(MeshCoreConnector connector) {
  final out = <DmThread>[];
  for (final contact in connector.contacts) {
    if (contact.type != advTypeChat) continue;
    if (connector.isThreadClosed(contact.publicKeyHex)) continue;
    final last = connector.lastMessageFor(contact);
    if (last == null) continue;
    out.add(
      DmThread(
        contact: contact,
        last: last,
        unread: connector.getUnreadCountForContact(contact),
      ),
    );
  }
  out.sort((a, b) => b.last.timestamp.compareTo(a.last.timestamp));
  return out;
}
