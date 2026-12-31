---
title: Use channels
---

# Use channels

A channel is a group conversation. Everyone whose radio holds the same channel
key can read it. The **Channels** tab lists the channels stored on your radio,
with a red badge for unread messages.

![Channel list](../assets/android/channels.jpg)

## Kinds of channel

| Kind | Who can read it |
|---|---|
| **Public** | Every MeshCore radio. The app won't delete it, and Offband firmware keeps it in the first slot. |
| **Hashtag** (`#name`) | Anyone who joins the same name. The key is made from the name, so nothing secret is shared. |
| **Private** | Only people you give the secret key to, by typing it in or by sharing a QR code or link. |

## Add a channel

Tap **+** at the bottom right, then choose to create a private channel, join a
private channel by its key, join the Public channel, or join a hashtag channel by
name. Your radio has a fixed number of channel slots.

### Join the Queen City Con channels

Radios with a screen (Heltec V4 TFT, Heltec V4 R8, T-Deck and T-Deck Pro)
running Offband firmware that has the **Queen City Con** switch can join the
conference channels in one step. The switch is in the **Experimental** section
of Settings, and appears only when your radio has it.

Turn it on and the radio adds the conference channels it doesn't already have.
The line under the switch says what happened, for example **Joined 4 channels**,
**Joined 3 · 1 already here**, or **Already joined** when the radio had them
all. **Joined 2 · 1 didn't fit** is shown as a warning: the radio ran out of
channel slots. The new channels appear in your channel list straight away.

Turning it on again re-adds any conference channel you left. Turning it off
removes nothing: the line reads **Channels kept · leave them from Channels**,
and you leave any you don't want from the channel list as usual.

## Read and send

Tap a channel to open it. With message tracing on (**Settings > App Settings >
Enable Message Tracing**), each message also shows its time, how many hops it took
and the repeaters it came through.

![Channel chat](../assets/android/channel-chat.png)

Type `@` to mention someone; the app suggests recent senders and contacts. Tap a
message's hop count to see its full route, hop by hop, and the same route on a map.

![Packet path](../assets/android/channel-message-path.png)

![Path on the map](../assets/android/channel-path-map.png)

### Quick replies

Long-press a message (right-click on desktop) for replies that send in one tap:

- **Reply with route:** tells the sender how many hops their message took and the
  repeaters it came through.
- **Reply with location:** tells the sender where you are, using your home
  location.
- **Reply with route and location:** both in one message.

The two route replies only show on messages that came through repeaters. Set your
home location in **Settings > App Settings > Location replies**. It is plain text,
such as a town, a grid square or a landmark, and nothing is read from GPS. If it
isn't set yet, the app asks for it the first time you send a location reply. If a
reply is too long for one message, the app shortens the list of repeaters and
keeps your location whole.

## Channel actions

Long-press a channel (right-click on desktop) to open its actions.

![Channel actions](../assets/android/channel-actions.jpg)

- **Edit channel:** rename it, or change a private channel's key. Renaming a
  hashtag channel changes its key, because the key comes from the name. Whenever
  the key changes, the app asks whether to **keep** the message history (it moves
  to the new key) or **delete** it.
- **Share QR Code:** show a code another person can scan to join. **Copy link**
  under the code copies the same channel as a link to send in a text or a chat.
  See [Open a shared link](#open-a-shared-link).
- **Phone notifications, Radio sound, Radio tone:** see
  [Notifications, sounds and radio tones](notifications-and-tones.md).
- **Delete channel:** removes it from the radio and deletes its message history.

Drag the handle on the right of a channel to change the order of the list.

## In a channel

The menu at the top right of an open channel has the notification, sound and tone
settings, **Set Region Scope** and **Clear Chat**.

![Channel menu](../assets/android/channel-chat-menu.png)

**Set Region Scope** limits how far your messages in that channel travel: only
repeaters that allow the chosen region pass them on. It needs repeaters in your
area that have regions set up. See
[Set a channel's region scope](region-scope.md) for the full walkthrough.

## Open a shared link

Channel and contact links from Offband start with `https://offband.app/add/`.
Tapping one:

- **On Android or iPhone with Offband installed:** opens Offband.
- **Anywhere else:** opens Offband in the web browser. Connecting a radio there
  needs Chrome or Edge.

Offband shows what the link adds and asks you to confirm before it changes
anything on your radio. If no radio is connected, it tells you, and asks again
once you connect one.

The channel or contact details are after the `#` in the link. Browsers don't send
that part to the website, so the key never reaches the server.

QR codes still hold a `meshcore://` link, so the MeshCore app can scan an Offband
QR code too.
