# Feature PLAN: Connecting to your radio

| | |
|---|---|
| **Feature** | [#1420](https://github.com/OffbandMesh/meshcore-client/issues/1420) · plan task [#1432](https://github.com/OffbandMesh/meshcore-client/issues/1432) · Citadel `meshcore-open-xgp` |
| **Serves** | A user request: offer the last radio when Offband opens, so people with many Bluetooth devices nearby don't hunt for theirs in the scan list. The owner added TCP address history and serial port memory. |
| **Status** | Draft. Approved when this PR merges. |
| **Owner** | @Strycher |
| **Last updated** | 2026-12-13 |

## At a glance

- **What:** when Offband opens, it shows the radio you last connected to, with Reconnect and Forget, whatever the connection type was. The TCP screen lists addresses used before, newest first. The USB screen shows which radio was last on each port and lets you name a port.
- **Why now:** Offband forgets the last radio when it closes. Every launch starts at an empty scan list, the TCP screen holds one address, and nothing says which COM port is which radio.
- **How:** Epic A saves the last connection and offers it on launch. Epic B keeps a TCP history. Epic C remembers serial ports. Epic D tests the whole Feature on hardware.
- **Done when:** on Android, iOS and Windows, closing and reopening Offband offers the last radio by name, and one tap reconnects it over Bluetooth, TCP or USB. On the web, the tap opens Chrome's device chooser, which the browser requires.

## 1. Diagnosis

Verified against client `dev` at `9a4653d3`, 2026-12-13.

| # | Finding | Evidence | Effect |
|---|---|---|---|
| D1 | The last radio is held in memory only. Nothing writes it to storage | `lib/connector/meshcore_connector.dart:433-435` declares `_lastDevice`, `_lastDeviceId`, `_lastDeviceDisplayName`; the only writes are assignments at `:5075-5077` and the test hook at `:5920-5921` | A fresh launch knows nothing about the last radio |
| D2 | Only Bluetooth sets them. `connectUsb` and `connectTcp` never do | `meshcore_connector.dart:4765` and `:4858`; neither touches `_lastDevice*` | Even in one session, a TCP or USB radio is not remembered |
| D3 | They are set when a Bluetooth attempt **starts**, before the radio answers | `_connectBle`, `:5075-5077`, runs before the handshake | Saving these as they are would remember a radio that never connected |
| D4 | Launch opens the scanner. It shows a radio's name only while auto-reconnect after a drop is running or has given up | `lib/main.dart:445-451`; `lib/screens/scanner_screen.dart:297-315`; `autoReconnectTargetName`, `meshcore_connector.dart:1367` | Nothing is offered at launch |
| D5 | TCP saves one address and one port, as settings | `lib/models/app_settings.dart:185-186`; `lib/screens/tcp_screen.dart:34-38` | No history; connecting to a second address replaces the first |
| D6 | The USB port list is one string per port, `port - description - hardware_id`. Nothing records which radio was on a port | `lib/services/usb_serial_service_native.dart:94`; `listUsbPorts`, `meshcore_connector.dart:4755` | The user has to remember that COM13 is the RAK4630 (owner report, 2026-12-13) |
| D7 | Connecting to a Bluetooth radio by its saved id, without a scan, already exists for the in-session retry | `retryLastDevice`, `meshcore_connector.dart:6147-6152`, `BluetoothDevice.fromId`; shipped in #997 | Epic A reuses it. Whether it works **after an app restart** on Android is not yet tested (risk R1) |

## 2. Scope

**In:**
- A saved record of the last successful connection: type, identifier or address, radio name, time. It survives a restart.
- A Reconnect card on the connect screen at launch: radio name, connection type, Reconnect, Forget. Scanning stays where it is.
- TCP: a list of addresses connected to before, newest first, tap to connect, remove one.
- USB: the radio last seen on each port shown next to it, and a name the user can give a port.
- User guide updates for all three.

**Out:**
- Connecting by itself at launch, or checking whether the radio is in range. The card only offers (owner, 2026-12-13).
- Any change to the in-session auto-reconnect after a drop (#996).
- A list of several remembered Bluetooth radios. One last radio only.
- TCP on the web, where TCP is disabled.

## 3. Decisions (owner, 2026-12-13)

| # | Decision |
|---|---|
| 1 | A Feature of its own, not part of #996 |
| 2 | The Reconnect offer doesn't care about connection type. It offers the radio last connected, and knows its type and its identifier or address |
| 3 | Offer only. No in-range check, no automatic connect. Reference: MeshMapper's Connection screen, with "Last Connected Device", the radio's name, Reconnect, Scan, Forget |
| 4 | Order: Bluetooth first (the user's ask), then TCP history, then serial ports |
| 5 | The record is written only after a connection **succeeds**, meaning the radio answered with its identity, so a failed attempt never replaces a good radio (from D3) |
| 6 | Stored app-wide in one new store under `lib/storage/`, not scoped per radio: it is the record of which radio to scope to |
| 7 | Every successful connect rewrites the record, so a radio renamed elsewhere shows its new name after the next connect. A factory reset with "delete app data" clears the record when it names that radio |
| 8 | The card follows the connection state. It is hidden while connected, and its Reconnect is disabled while connecting or while auto-reconnect after a drop is running. When auto-reconnect gives up, the card's Reconnect is the one control; the status bar's separate Retry goes, so there is never a Retry and a Reconnect side by side |

## 4. Epics

Tasks are 3 to 4 points or less. Each Epic ends with a verification task and gets one PR. Each Epic's first task writes the diagnosis as failing tests.

### Epic A: Remember the last radio and offer Reconnect on launch ([#1421](https://github.com/OffbandMesh/meshcore-client/issues/1421))

| Task | Pts |
|---|---|
| **A1 · Failing tests:** a successful Bluetooth, TCP or USB connect leaves a saved record that survives a new connector; a failed attempt leaves the old one. Fail on `dev` | 2 |
| **A2 · The record and its store:** `LastConnection` (type, id or host and port or port name, radio name, time) in a new store; written by all three connect paths once the radio has answered; Forget clears it; factory reset with "delete app data" clears it for that radio (decision 7). A1 passes | 3 |
| **A3 · The Reconnect card:** on the connect screen at launch, name, type icon, Reconnect, Forget, following decision 8. Reconnect calls the existing connect for that type; on the web it opens Chrome's chooser. A USB port that isn't plugged in shows "not plugged in", with Reconnect disabled and a Choose port action that opens the USB screen. Widget tests for each type, each connection state, large text, and no record | 4 |
| **A4 · Hardware check of R1:** reconnect a Bluetooth radio after a full app restart on Android and iOS, with no scan first. If it fails on either, Reconnect runs a short scan for that radio, and A3's tests cover that path | 2 |
| **A5 · Guide and strings:** the getting-started guide, new strings English only with `untranslated.json` committed | 1 |
| **A6 · Epic verification** | 1 |

### Epic B: TCP address history ([#1422](https://github.com/OffbandMesh/meshcore-client/issues/1422))

| Task | Pts |
|---|---|
| **B1 · Failing tests:** two different addresses connected in turn both remain, newest first; the same address twice appears once | 1 |
| **B2 · History in the store:** host and port, newest first, no duplicates, capped (choice 2); today's single saved address becomes the first entry so nothing is lost | 3 |
| **B3 · The list on the TCP screen:** tap to fill and connect, remove one entry. Widget tests | 3 |
| **B4 · Guide and strings** | 1 |
| **B5 · Epic verification** | 1 |

### Epic C: Serial port memory and names ([#1423](https://github.com/OffbandMesh/meshcore-client/issues/1423))

| Task | Pts |
|---|---|
| **C1 · What identifies a port:** record the real `hardware_id` strings on Windows, macOS, Linux and Android for two radios of the same model, and across a replug into another socket. Decide what a port's memory is keyed on from that evidence, never from a guess (risk R2) | 2 |
| **C2 · Failing tests, then the store** (starts only once C1 has decided the key; if C1 finds no stable key on a platform, that platform keys on the port name and says so on screen): the radio name seen on a port is remembered across restarts; a user's name for a port wins over it | 3 |
| **C3 · The USB screen:** each port shows its user name or last radio, and can be renamed. Widget tests | 3 |
| **C4 · Guide and strings** | 1 |
| **C5 · Epic verification** | 1 |

### Epic D: Integration Testing ([#1424](https://github.com/OffbandMesh/meshcore-client/issues/1424))

| Task | Pts |
|---|---|
| **D1 · Hardware matrix:** Bluetooth on Android, iOS, Windows and Chrome; TCP on Android and Windows; USB on Windows and Android. For each: connect, close, reopen, Reconnect, Forget. Switching types: the offer always follows the most recent. Auto-reconnect after a drop still behaves as before | 3 |
| **D2 · Owner sign-off** | 1 |

## 5. Order and dependencies

A first: it creates the store that B and C add to, and it answers the user. B and C both touch the store A adds and must follow it; they touch different screens (`tcp_screen.dart`, `usb_screen.dart`). B before C, per decision 4. D last.

## 6. Grants and authorization

| Term | Proposed | Why |
|---|---|---|
| **What merging this plan authorizes** | Building Epics A, B and C in order, each on its own branch and PR, stacked | The design is settled here |
| **Merges** | Held to the end. The owner tests the finished Feature, then merges | CLAUDE-BASE: hold every merge to the end of the Feature |
| **Epic verification** | Owner | Each Epic changes a screen the owner uses daily |
| **Owner steps during the run** | One: the hardware check in A4 needs a phone and a radio, unless the owner hands me the bench | Restart behaviour can't be shown in a widget test |
| **Stops** | R1 or R2 coming out badly; anything outside this plan | |
| **Flash** | None | The client never flashes a radio |

```grant-terms
{
  "epic_chain": [1421, 1422, 1423, 1424],
  "chain": true,
  "verification": { "mode": "owner" },
  "merge": { "budget": 3, "basis": "One PR each for Epics A, B and C. Epic D is the owner's hardware testing and merges nothing." },
  "flash": null,
  "reset": null,
  "expires_after_hours": 168
}
```

`expires_after_hours` basis: three small Epics at interactive pace around the owner's day job, with two hardware checks (A4, C1) that wait on him. 168h is the maximum and beats a re-mint mid-chain.

## 7. Can't-tell branches

| Where | Can't tell what | Does |
|---|---|---|
| Reading the saved record at launch | The stored value is missing, unreadable, or from a newer format | **Stop.** No card shown; one log line. Never a crash, never a guessed radio |
| A record whose connection type this platform can't use (TCP on the web; USB where unsupported) | Whether the user can reach it at all | **Stop.** No card shown |
| Reconnect to a Bluetooth radio | Whether it is in range | **Stop.** One ordinary attempt; on failure, the existing connect error shows, the record stays, Scan is right there. No retry loop added |
| Reconnect on the web | Whether Chrome will connect without a gesture | **Ask.** Reconnect opens Chrome's device chooser |
| A saved USB port that is not in today's port list | Whether the radio moved to another port | **Ask.** The card says the port isn't plugged in, Reconnect is disabled, and Choose port opens the USB screen. Never opens a port blind |
| Reconnect to a USB port that won't open (another program, or a second Offband window, holds it) | Who holds it | **Stop.** The existing `connectUsb` error path shows the error; the record stays |
| Tapping Reconnect while a connect, a disconnect or auto-reconnect is in progress | Which attempt should win | **Stop.** Reconnect is disabled in those states (decision 8) |
| A port whose hardware id is missing, or shared by two plugged-in radios | Which radio it is | **Stop.** No automatic label for that port; a user's own name stays on the port name only |
| A connect that opens the link but the radio never answers with its identity | Whether it is a radio | **Stop.** Nothing is saved (decision 5) |

No branch proceeds without confirming its condition, so no fail-open grant is needed.

## 8. Verification

- **Named command:** `flutter analyze --fatal-infos --fatal-warnings` and `flutter test`, as CI runs them, with the output on each Epic's PR.
- **Acceptance bar:** each Epic's first task's tests, shown failing on the branch it stacks on (Epic A on `dev`, B on A's branch, C on B's) and passing on its own; then Epic D's matrix on hardware.

## 9. Done when

- Closing and reopening Offband offers the last radio by name, for Bluetooth, TCP and USB alike, and Reconnect connects it.
- Forget removes the offer, and it stays gone after a restart.
- A failed connection never replaces the remembered radio.
- The TCP screen lists earlier addresses, newest first; one tap connects.
- The USB screen says which radio was last on each port, and a port can carry a name the user gave it.
- Auto-reconnect after a drop behaves as before.
- Owner sign-off on Epic D.

## 10. Risks

| # | Risk | Handling |
|---|---|---|
| R1 | Connecting by saved id after a restart, with no scan, may fail. On Android the id is the radio's address; on iOS it is an id the phone assigns, which a reinstall changes. Unverified (D7 covers only within a session) | A4 tests both on hardware before the Epic closes; the fallback is a short scan for that radio. After a reinstall there is no record at all, which is the honest result |
| R4 | The TCP history holds private addresses (home network, VPN) | It stays on the device in app storage and each entry can be removed. The list itself is never logged. The existing connect log line already names the address being connected to (`meshcore_connector.dart:4872`); this plan doesn't change that line |
| R2 | Port names drift between replugs, and the hardware id may not identify one radio when two of the same model are plugged in | C1 measures it on every platform first; Epic C's keying follows the evidence, and the can't-tell row above covers a shared id |
| R3 | The card adds weight to a screen people use to scan | It sits above the list and takes one row's height when there is a record, nothing when there is none; A3's tests check large text |

## 11. Your choices

| # | Question | Option A | Option B | Rec. | Your choice |
|---|---|---|---|---|---|
| 1 | Where the offer appears at launch | A card at the top of today's connect screen, with the scan list below | A separate Reconnect screen like MeshMapper's, with Scan to go on to the list | ⭐ A | |
| 2 | How many TCP addresses to keep | The last 10 | No limit | ⭐ A | |
| 3 | What a USB port shows by default | The last radio's name automatically, and a name the user gives overrides it | Only a name the user gives | ⭐ A | |

## 12. Alternatives considered but not chosen

- **Connect by itself when the last radio is in range:** the original request's stronger form. Not chosen by the owner: offering is enough, and Bluetooth can't tell "in range" without a scan.
- **Extend #996's auto-reconnect to launch:** #996 is bounded retry after a drop; folding launch into it would mean a retry loop at startup with no user action.
- **Save in `AppSettings` next to the TCP address:** settings are preferences; a connection log with a list and per-port names is its own store.

## 13. Carried-in work

| Item | Goes to |
|---|---|
| Today's single saved TCP address and port | Epic B2: becomes the first history entry |
| `_lastDevice*` in-memory fields (#996/#997) | Unchanged. Epic A writes the saved record alongside them |

When this plan merges, each Task gets a GitHub issue and a Citadel task under its Epic, per canon.
