---
title: Install the app and connect your radio
---

# Install the app and connect your radio

## Get the app

| Platform | Where |
|---|---|
| Android | [Google Play](https://play.google.com/store/apps/details?id=app.offband.meshcore), or the `.apk` on the [releases page](https://github.com/OffbandMesh/meshcore-client/releases) |
| iPhone | [App Store](https://apps.apple.com/us/app/offband-meshcore/id6829124741), iOS 16.4 or newer |
| Windows, macOS, Linux | The `offband-windows-x64.zip`, `offband-macos.zip` and `offband-linux-x64.tar.gz` downloads on the [releases page](https://github.com/OffbandMesh/meshcore-client/releases) |
| Web | [offband.app](https://offband.app) in Chrome or Edge |

The web app uses Web Bluetooth, which works only in Chromium-based browsers
(Chrome, Edge) and not in any browser on iPhone or iPad; on an iPhone, use the
App Store app. TCP connections are not available on the web.

## Connect

Your radio must run MeshCore **companion** firmware. A repeater or room-server
image can't be connected to directly; manage those from the app with a
[repeater login](repeaters.md).

- **Bluetooth:** scan from the app's first screen and pick your radio, then enter
  its pairing PIN when your device asks for it:
    - A radio with a screen shows a new PIN on its screen each time it starts.
    - A radio without a screen, such as the SenseCAP T1000-E or a QCC badge
      without a display, uses **123456**.
    - Once you set your own PIN, the radio uses that instead. See or change it
      under **Settings > Actions > BLE pairing PIN**.
    - Devices already connected to your phone that don't look like a radio,
      such as a watch, PC or headphones, are listed apart under **Connected to
      this phone**, collapsed, with a **Connected** badge instead of a signal
      bar. Open the group only if your radio is in it: a radio another app
      connected shows up there too. If you tap a device that turns out not to
      be a radio, the app stops listing it.
    - On Windows, the scan lists only devices with a radio name, such as
      `MeshCore-` or `Offband-`.
- **USB:** plug the radio in and choose its serial port.
    - Each port shows the radio that last connected on it, such as
      **COM13 · Last seen: RAK4630**. The app learns this the first time a
      radio connects on a port, and updates it when a different one does.
    - To give a port your own name, tap its pencil. Your name replaces the
      radio's; **Clear** brings the radio's name back.
    - If your computer gives the radio a different port after you replug it,
      the old port keeps its label until another radio connects there.
    - On the web, ports are listed by what Chrome calls them, so they can't
      be named.
- **TCP:** enter the host and port of a radio that is reachable over your
  network. Not available on the web.
    - Under **Recent addresses**, the TCP screen lists the last 10 addresses
      a radio answered on, newest first, with that radio's name. Tap one to
      connect to it again; tap its **X** to remove it from the list.
    - An address that never reached a radio isn't added.

### Reconnect to your last radio

After a radio has connected once, the app's first screen shows it in a
**Last connected radio** card, by name, with how it was connected. This works
for Bluetooth, USB and TCP alike, and the card is still there the next time
you open the app.

- **Reconnect** connects to that radio again, at the address it last had. It
  doesn't check first whether the radio is in range: if it isn't, the
  connection fails, you see why, and the card stays.
- **Reconnect automatically when the app opens:** tick this if you always or
  mostly use the same radio. Each time the app opens, it tries that radio once
  without you tapping anything. If it fails, you see why and can choose from
  the connect screen. It's off until you tick it.
- **Forget** removes the card until another radio connects.
- On the web, Reconnect for a Bluetooth radio opens Chrome's device chooser,
  because Chrome connects only to a device you pick there. For the same
  reason, the web can't reconnect a Bluetooth radio automatically.
- For a USB radio, the card says when its port isn't plugged in. Reconnect
  then opens the USB screen, which says so too and lists the ports that are
  there.
- You can always ignore the card and connect another way, with the buttons
  at the bottom of the screen.
- Reconnect is off while another connection is in progress.

The card changes only when a radio actually answers, so a failed attempt
never replaces it. A factory reset that deletes the radio's app data also
removes it from the card.

## Find your way around

Once connected, the app opens on four tabs, in this order along the bottom:

| Tab | What it's for |
|---|---|
| **DMs** | Your direct conversations, newest first, and any message request waiting for you |
| **Channels** | Group conversations: Public, hashtag channels and private channels |
| **Contacts** | People, repeaters and other nodes your radio knows |
| **Map** | Nodes with known positions, path traces and line-of-sight checks |

DMs and Channels sit together because they are the two that carry unread
marks. A red dot on either means something arrived there.

![Channel list](../assets/android/channels.jpg)

The top of each tab shows your radio's name, battery level and the signal of the
last packet it heard. The menu button at the top left opens the side panel,
which holds a list you can jump straight into: your channels on the Channels
tab and inside a channel, your conversations on the DMs tab and inside a
conversation. You can pin the panel open on a wide window. At its bottom are two buttons: the red arrow is
**Disconnect** and the gear is **Settings**. Touch and hold either one, or
point at it with the mouse, to see its name. Disconnecting
from any tab, or the radio dropping the connection, takes you back to the
connect page.

![Side panel](../assets/android/channel-drawer.jpg)

### Experimental settings

Some features are still being tested. They live in an **Experimental** section
of Settings, which is hidden until you turn it on, and each one starts off.

- **Android, Windows, macOS and Linux:** open **Settings > Device Info** and tap
  **Build** seven times.
- **iPhone and iPad:** open **Settings > App Settings** and turn on **Show
  Experimental settings**.

**Disable experimental features**, at the bottom of the section, turns every
experimental feature off and hides the section again. On iPhone and iPad,
turning off **Show Experimental settings** does the same.
