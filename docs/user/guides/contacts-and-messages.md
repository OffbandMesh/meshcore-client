---
title: Message contacts directly
---

# Message contacts directly

The **Contacts** tab lists the nodes your radio knows: people (chat nodes),
repeaters, room servers and sensors. Each row shows the route to it (Flood or a
hop count), part of its public key and when it was last heard.

![Contact list](../assets/android/contacts.png)

Use the filter button at the top right to sort by latest message, last heard or
name, and to show only favorites, one kind of node, or contacts with unread
messages.

![Sort and filter](../assets/android/contacts-sort-and-filter.png)

## Add a contact

Nodes are added when your radio hears their advert, if automatic adding is on
for that kind of node (**Settings > Contacts**). Nodes heard but not added are in
the menu at the top right under **Discovered Contacts**.

![Contacts menu](../assets/android/contacts-menu.png)

The same menu can add a contact by public key or by scanning their QR code, and
shows **My contact QR** for others to scan. Under the code is your contact link,
which **Copy** puts on the clipboard to send in a text or a chat. The code and the
link work even if the other person has never heard your advert. See
[Open a shared link](channels.md#open-a-shared-link) for what happens when they
tap it.

You can also paste a contact link into **Add by public key**.

![My contact QR](../assets/android/my-contact-qr.png)

## Let others find you

The broadcast button next to the menu sends your advert so other radios can add
you:

- **Zero Hop Advert** reaches only radios that hear you directly.
- **Flood Advert** is repeated across the mesh.

The same menu can copy your advert to the clipboard, or add a contact from an
advert someone else copied.

![Advert menu](../assets/android/contacts-advert-menu.png)

## Send a direct message

The **DMs** tab is the conversation list: every person you have exchanged
direct messages with, newest first, and the unread count on the tab itself.
Repeaters, room servers and sensors are not listed there even if they have
answered a command, because DMs is for conversations and Contacts is the node
directory.

Tap a conversation to open it, or tap a chat contact on the Contacts tab.
Your sent messages show a check mark once delivery is confirmed, and the
round-trip time. A message that needed another try shows its retry count.

An open conversation keeps the tab bar along the bottom, so you can see an
unread mark arrive on Channels and switch without backing out first. The menu
button at the top opens the side panel, which lists your other conversations:
tap one to go straight there. It works the same way inside a channel.

### Close a conversation

The menu on a conversation has **Close conversation**, which takes it out of
the list without deleting anything. The messages stay on the radio's history,
and the chat still opens from the Contacts tab.

A closed conversation comes back by itself as soon as there is a new message
in it, whether you send one or they do. Opening it from Contacts to read old
messages leaves it closed, and its chat menu then offers **Show in DMs** to
put it back. **Undo** also appears for a moment after you close one, in case
you did not mean to.

Closing a conversation marks it read, so the unread badge never counts
messages in a conversation that is not in the list.

Closing is per radio: a conversation you closed on one radio is untouched on
another. To remove the messages as well, open the chat and use **Clear message
history** instead, which cannot be undone.

A direct message is encrypted between two radios, so it only arrives once each
radio holds the other's public key. If the person has never heard your advert,
see [Message someone who doesn't have your key](message-requests.md).

![Direct chat](../assets/android/chat.png)

## Routing

The route button at the top of a chat chooses how messages reach this contact:

- **Auto (use saved path):** use the route learned from earlier messages, and
  flood when there isn't one.
- **Direct:** send with no repeaters. The message arrives only if the contact's
  radio hears yours directly.
- **Force Flood Mode:** always flood.

![Routing mode](../assets/android/chat-routing-mode.png)

## Contact menu

The menu at the top right of a chat has **Contact Info**, **Telemetry**,
**Contact Settings**, **Clear Chat** and **Block**.

![Contact menu](../assets/android/chat-menu.png)

**Contact Info** shows the node type, route, last-heard time, location and full
public key.

![Contact info](../assets/android/contact-info.png)

**Contact Settings** controls what this contact may receive from your radio:
battery and basic telemetry, location, environment sensors, and whether they may
run CLI commands on your radio (**Remote CLI**).

![Contact settings](../assets/android/contact-settings.png)

Blocked contacts are listed under **Settings > Blocked**.
