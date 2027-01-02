# Changelog

All notable changes to Offband Meshcore. Pre-releases are tagged `-beta.N` / `-rc.N`.

## [1.9.0] - 2026-12-14

A DMs destination (Feature #1398, Epic E1), the client half of single-key DM introductions
(#1267, firmware Feature OffbandMesh/meshcore-firmware#2327, unreleased), and Connecting to
your radio (Feature #1420). Fixes for open-time chat history, the own position at 0,0, the
side panel footer and damaged RX frames. Database schema unchanged (2). New UI strings are
English-only in every other locale (`untranslated.json`, 509 keys per locale; #1322).

### Upgrade notes

- The bottom bar is DMs, Contacts, Channels, Map: `DmsScreen` is index 0 and the DM unread dot
  moves off Contacts (#1405, #1406).
- `MessageStatus` gains two appended values, 4 awaiting acceptance and 5 not accepted. A build
  older than this one skips a stored message in either state, with a log line, and keeps the
  rest of the chat (#1393).
- New app-wide stores: `last_connection` (#1435), TCP history capped at 10 (#1442), USB port
  names keyed by port name (#1450, #1451).

### Added

- `lib/screens/dms_screen.dart`: chat contacts with history, by contact type, newest first,
  built from a summary of every conversation on disk rather than those loaded this session
  (#1407, #1414).
- Close a DM thread: per-radio closed set, reopened by a new sent or received message (not a
  CLI frame), Undo snackbar and **Show in DMs** in the chat menu; closing marks it read
  (#1425).
- Single-key DM introductions, sender side: new message states and the recipient radio's
  outcome shown in the chat (#1267). Recipient side: `INTRO_INBOUND` (`0xC5 0x23`) parsed into
  a request list, reconciled by the radio's sweep (#1401), with an in-app banner over any
  screen (#1410).
- Reconnect card for the last radio on the connect screen, every transport, with Reconnect and
  Forget; written only when the radio answers its identity in the handshake (#1435, #1436).
  Opt-in one-shot reconnect at launch (#1447).
- TCP screen lists recent addresses a radio answered on, newest first (#1442, #1443).
- USB screen shows the radio last seen on each port and lets the user name a port (#1451,
  #1452).

### Fixes

- `ChatScreen` reads the contact's history from the store on open, instead of waiting for
  that contact's sync frame (#1431).
- `MeshCoreConnector.selfPosition` is null unless `hasValidLocation`; message path, path trace,
  main map, line of sight and the SNR indicator use it. With no position, routes start at the
  first hop with a location; a null position no longer crashes the message path map (#1386).
- Side panel footer is two `IconButton`s with tooltips, so labels no longer break mid-word at
  large text sizes (#1381).
- `_handleRxData` drops frames the firmware's `Dispatcher::tryParsePacket` would refuse, and
  `recordHop` lists a repeater ID only on its second sighting (#1392).
- A held DM introduction no longer drives a once-a-second contact re-sync (#1399), and a held
  introduction is decided by the deadline it was armed for (#1416).

### Build and CI

- `pubspec.lock` matches the vendored BLE plugin's `8.2.2+offband.2` (#1396).
- Observer watchdog test margin raised from 30 ms to 150 ms (#1417).
- Linux build removes the runner's `packages.microsoft.com` apt source before `apt-get update`
  (#1456).

## [1.8.4] - 2026-12-01

Fixes for the three defects the 1.8.3 hardware report found in the 1.8.3 UI pass: chips in a
`WidgetSpan` scaled twice, the Map tab never left on disconnect, and app-bar titles cut off.
Database schema unchanged (2). No new UI strings.

### Upgrade notes

- New `FitAppBar` (a `PreferredSizeWidget` taking AppBar's parameters) replaces `AppBar` on
  every screen whose title is an `AppBarTitle`; `AppBarTitle` wraps instead of ellipsizing
  (#1364).

### Fixes

- Mention and contact-card chips are wrapped in `MediaQuery.withNoTextScaling`, so only the
  `WidgetSpan`'s own scaling applies (flutter#126962); at 1.5x text they drew at 30.25 pt
  beside 22 pt text (#1363).
- `_MapScreenState` uses `DisconnectNavigationMixin` like the other connected tabs, so a
  disconnect on the Map returns to the connect page (#1334).
- `AppBarTitle` (20 pt title, 14 pt subtitle) sets `softWrap: true`, `overflow: visible` and
  never shrinks. `FitAppBar` measures the title where it sits and grows the toolbar to fit,
  never below 56, painting nothing until it has. The older title in `widgets/app_bar.dart`
  (Map, Contacts, Channels) wraps the same way. 27 screens (#1364).

## [1.8.3] - 2026-12-01

Nearby Repeaters cut at each packet's own hop width; one shared app-bar title, signal glyph,
composer decoration and opaque navigation bar; linkified text follows the system text scale;
mention-first MeshCore One reactions; scanner hygiene (honest systemDevices merge, not-a-radio
memory, OS-connected group, Windows live-scan name filter); vendored Android plugin serializes
`disconnectAllDevices`. Database schema unchanged (2). The #1270 and #1272 work was finished
before 1.8.2 but never pushed; it ships here (#1343).

### Upgrade notes

- `AdaptiveAppBarTitle` removed for `AppBarTitle`; the DM header subtitle loses its dotted
  underline and tap (#1275).
- New global SharedPreferences key `non_radio_device_ids`, classified `globalOnPurpose` in the
  scoping inventory (#808).
- 3 new UI strings (`scanner_connectedBadge`, `scanner_connectedToPhone`,
  `scanner_connectedToPhoneHint`), English-only in all 17 other locales.
- Vendored `flutter_blue_plus_android` 8.2.2+offband.2 (#794).

### Nearby Repeaters (Epic #1269)

- `_handleRxData` cuts the last hop at the packet's own width (path-length high 2 bits), for
  adverts too; `DirectRepeater.recordHop` merges prefix-related IDs and keeps the longer;
  topology ingest takes only packets at the radio's own width (#1270).

### UI consistency (Epic #1272)

- `SignalIcon`: Material Symbols triangle family, filled, distinct per tier, at all five call
  sites (#1273).
- `QuickSwitchBar` is an opaque Material `NavigationBar`; no `BackdropFilter`; the shell drops
  its SafeArea (#1274).
- `AppBarTitle` on every app bar: app-bar title style, 14 normal subtitle, ellipsis (#1275).
- `composerDecoration` shared by the DM text, DM GIF-only and channel composers (#1276).
- `buildLinkifyText` passes the system scaler's factor at the message font size to
  flutter_linkify, which defaulted to 1.0 (#1277).

### Reactions

- `PocketMeshReaction.parse` accepts mention-first `@[sender]{emoji}\n{hash}`; one grapheme
  required in every form; keycap emoji accepted, bare digits, `#` and `*` not (#1265).

### Scanner (Epic #806)

- systemDevices merge keeps every OS-connected device (#49) without fabricated
  `serviceUuids`; `rssi 0` is an OS-connected sentinel (`isSystemConnected`); Windows
  live-scan filtered by `matchesDeviceNamePrefix` (case-insensitive, gains `Offband-`) (#807).
- `NonRadioDeviceStore`: ids whose user-initiated attach found no NUS service; suppressed in
  the merge; recorded only when `_connectBle(auto: false)` (#808).
- Non-radio-looking OS-connected devices in a collapsed "Connected to this phone" group with a
  connected badge (#809).

### Android

- `disconnectAllDevices` takes `mMethodCallMutex` on the engine-detach and adapter-off paths;
  `flutterRestart` passes `callerHoldsMutex=true`; maps cleared under a short lock, blocking
  disconnect/close outside it; `handleConnectionStateChangeLocked` core (#794).

### CI, tooling, docs

- `flutter-build-retry.sh`: every native `flutter build` in CI and release workflows re-runs,
  3 attempts in all, only on "Building native assets failed"; proven by a build.yml step
  (#1347).
- Radio channel notify plan of record (#545); docs-only CI note in CONTRIBUTING (#930).

### Known issues

- #1121 Phone notifications Off can still notify.
- #1167 Contacts, including favorites, disappear with overwrite off; removals logged.
- #1123 Factory reset leaves stale data for that radio on other devices.
- #1132 On firmware 1.7.0, boards with a display and no controllable LED still show the LED
  switch (needs the firmware tags).
- #1124 `_sendIndicatorSet` never clears its pending-write flag.
- #1134 Position Reporting Interval reports success when the radio refuses it (T1000-E).
- #1187 No BLE disconnect reason on Windows, Linux and web.
- #1284 `meshcore://` not registered on Windows and Linux.
- #1066 Two capability reads still use `FIRMWARE_VER_CODE`.
- #1230 Inbound DM duplicate suppression is untested and its window unsized.

## [1.8.2] - 2026-11-30

Share links (`meshcore://` and `https://offband.app/add/`) open in the app with a confirm
before any add; region scope and the Cyr2Lat setting keyed by channel PSK instead of slot
index, with a scope banner; iPad native; Android 17 stale keyboard inset repaired. Database
schema unchanged (2). New dependency `app_links` 7.2.2 (Apache-2.0).

### Upgrade notes

- Region scope and Cyr2Lat keys move from `<deviceKey>_<index>` to `psk_<pskHex>` on first
  read, best effort: the current slot's occupant adopts the index-keyed value, which is then
  removed. A scope already moved by a reshuffle binds to that occupant once (#1256, #1257).
- Share and Copy Link emit `https://offband.app/add/{channel,contact}#...`; QR data stays
  `meshcore://` (#1288).
- 9 new UI strings, English-only in all 17 other locales; `iosOnMac_title` and
  `iosOnMac_body` reworded; `untranslated.json` regenerated.
- `offband.app` starts serving `/.well-known/assetlinks.json` and
  `/.well-known/apple-app-site-association` when this release reaches `main` (#1287, #1329).

### Share links (Feature #1280)

- `LinkRouter` parses channel, contact and legacy advert links, holds the latest until it can
  confirm; `LinkRouterHost` on the home route shows the confirmation. No radio: waits with a
  persistent message. Channel links also wait for the channel table sync. Hashtag channels
  derive the key from the name. Malformed links get a persistent message. Advert payload
  capped at 255 bytes (#1289).
- `confirmAndAddSharedChannel` shared by the QR scanner and the router (#1289).
- OS registration: Android intent filter for `meshcore`, `flutter_deeplinking_enabled=false`;
  iOS and macOS `CFBundleURLTypes`, iOS `FlutterDeepLinkingEnabled=false`; `app_links` passes
  OS links to the router. Windows and Linux wait on the installer (#1291, #1284).
- Android App Links (`autoVerify`, https, offband.app and dev.offband.app, `/add/`);
  `web/.well-known/assetlinks.json` with the release key SHA-256, served as JSON; the web
  client reads the link from its address and clears it with `history.replaceState`. Fields
  sit in the fragment, never sent to the server (#1287).
- iOS Universal Links: `Runner.entitlements` with `applinks:offband.app` and
  `applinks:dev.offband.app`; `apple-app-site-association` for `/add/*`; App Store profile
  regenerated with Associated Domains (#1329).
- `share_link_forms.dart` converts between forms; `Channel.fromShareUri` and
  `Contact.fromShareUri` read both, path case-insensitive. Channel QR dialog gains Copy link;
  My contact shows and copies the https link (#1288, #1311).
- User manual page (#1337).

### Region scope (Epic #1255)

- `ChannelRegionScopeStore` keyed by PSK, index fallback only while the PSK is unknown
  (warn on read, error on write), one-time migration, stale index value removed on write
  (#1256).
- `channel_settings_store` (Cyr2Lat) same keying and migration (#1257).
- Region-scope banner on the channel chat: tap opens Set Region Scope, dismissal held in
  memory per PSK for the session (#1258).

### Android

- `StaleKeyboardInsetGuard` (Android 30+, channel `meshcore_open/keyboard_insets`): after
  500 ms of quiet metrics and lifecycle, a nonzero Flutter inset that Android reports as
  keyboard-hidden is re-applied with `requestApplyInsets()`; WARN on repair, INFO when
  cleared, ERROR when still stale or the native call fails. Works around
  flutter/flutter#191156 until the pinned Flutter carries flutter/flutter#191453 (#1231).
- The guard runs from the root widget (`StaleKeyboardInsetRepair`) and gates on
  `defaultTargetPlatform`, so tests reach it (#1283).

### Apple

- `TARGETED_DEVICE_FAMILY = "1,2"`; `ios-assert-ipad.sh` requires `UIDeviceFamily` 2 on the
  unsigned and signed builds, with a negative test (#1340).
- `iosOnMac` notice reworded for the iPad app on a Mac (#1340).
- Signed iOS lane asserts both associated domains in the signed app, after first refusing a
  wrong domain (#1329).

### CI, tooling, docs

- `tools/l10n/check_arb.py`: placeholders, plural/select, stale or duplicate keys, strings
  left in English; missing keys reported (#1323).
- `macos-manual.yml`: manual signed macOS build from `main`, attached to an existing release
  (#1247).
- `play_release.py`: a completed release replaces the track's completed release (#1250).
- iOS altool check accepts a validation that passed with warnings (#1243).
- Generated plugin registrants pinned to LF (#1238).
- Remote CLI switch tests compare the flags byte, not the timestamped frame (#1253).
- `offband_logs.py list` flags uploads decrypted locally but never marked seen (#1318).
- Plans of record for region scope identity and share links; Feature #1190 outcomes (#1260,
  #1316, #1320).

### Known issues

- #1121 Phone notifications Off can still notify.
- #1167 Contacts, including favorites, disappear with overwrite off; removals logged.
- #1123 Factory reset leaves stale data for that radio on other devices.
- #1132 On firmware 1.7.0, boards with a display and no controllable LED still show the LED
  switch (needs the firmware tags).
- #1124 `_sendIndicatorSet` never clears its pending-write flag.
- #1134 Position Reporting Interval reports success when the radio refuses it (T1000-E).
- #1187 No BLE disconnect reason on Windows, Linux and web.
- #1284 `meshcore://` not registered on Windows and Linux.
- #1066 Two capability reads still use `FIRMWARE_VER_CODE`.
- #1230 Inbound DM duplicate suppression is untested and its window unsized.

## [1.8.1] - 2026-11-27

Contact adds confirmed by the radio, full-radio handling and prune; Bluetooth radio switch no
longer misfiles channel history; DM flood fallback unconditional with a measured ACK window;
encrypted log upload to Offband with a crash, ANR and unexpected-exit offer; location follows
the newest advert; channel repeat matching by exact second; CLI gated on advert tags
`0x06`/`0x07`. Database schema unchanged (2).

### Upgrade notes

- One-time startup cleanup moves cross-radio channel copies to `held_1163_copy` (copy =
  identical receive time; original = the radio connected at receipt). Not deleted; undecidable
  copies left in place (#1163).
- A stored zero-hop path override normalizes to Auto (in `setPathOverride`, both contact
  stores on load, path resolution, `pathBytesForDisplay` and labels) (#1223).
- Installs with no stored `max_message_retries` go from 5 attempts to 3 (#316).
- `autoRouteRotationEnabled` and `clearPathOnMaxRetry` deleted; their l10n keys are left in
  the ARB files, inert (#1223).
- 67 new UI strings, English-only in all 17 other locales; `untranslated.json` regenerated.

### Log upload (#1190)

- Envelope: ephemeral X25519, HKDF-SHA256, AES-256-GCM with the 53-byte header as additional
  data; Dart output matches Python `cryptography` vectors byte for byte (#1208).
- Upload client seals to key id `7fbd1b06` and POSTs to `logs.offband.app`; 413, 429,
  400/411, other statuses, no network and no answer each map to their own reason; a package
  over 25 MB sealed is refused before sending (#1209).
- Send to Offband next to Share on both log screens and in Debug settings: consent text,
  optional note, name and email (sealed in `sender.json`, never in headers), reference code
  with Copy, persistent failure with Retry of the kept package (#1210). Web zips the in-memory
  log through the same redactor (#1211).
- Package builder and redactor: password and PIN bytes blanked in logged frames and CLI text;
  private key keeps its first 3 bytes; every sendable code classified, unclassified fails a
  test; Share, Save and Send build the same package (#1204, #1205, #1206).
- Run marker: unexpected exit when left on screen, OS reclaim when left in background (never
  offered), unreadable marker asked about; new Android ANR and crash exit records name the
  failure, backfilled ones ignored; web counts only unhandled errors (#1213).
- Next-launch banner (Send, Not now, Don't ask again); "Send crash logs automatically" off by
  default, auto-send failure falls back to the banner (#1214).
- `tools/logs/offband_logs.py`: `keygen`, `list`, `pull <code>` (download, decrypt, unpack,
  mark seen, comment on the intake issue); an untrusted upload's paths are bounded (#1195,
  #1216, #1217).
- Play Data Safety and App Store privacy answers in
  `docs/initiatives/standalone/1190-log-upload/STORE-DISCLOSURES.md` (#1220).

### Direct messages

- Final attempt always clears the radio's path (`CMD_RESET_PATH`) and floods, including for a
  hand-picked override; the override is re-written to the radio only when it changes, keyed
  on the route. Per-attempt `CMD_ADD_UPDATE_CONTACT` removed. "Direct" removed (#1223,
  #1222).
- Attempts numbered from 1 in the UI and the AckHash log line (#1223).
- DM ACK window floored at 12500 ms (p90 of 24 measured round trips, OB-ZRNBY), radio
  `est_timeout` used as a floor, clamped to 60 s; default attempts 5 to 3. Floor is on the DM
  path only; `calculateTimeout` stays unfloored for the CLI budget (#316).

### Contacts

- `addContactByKey`, `importDiscoveredContact`, `importContact` await OK/ERR (5 s) and return
  `ContactAddResult`; persistent errors; DM refused by the radio fails at once via
  `failAwaitingSendOnRadioError` (#1028).
- Full radio detected from sync count, ERR 3, push `0x90`, push `0x8F`; add held behind
  remove-suggested / prune / cancel; `0x8F` drops the contact to Discovery, messages kept
  (#1028).
- Prune stale contacts: 15/30/90 days, favorites never listed, one radio-confirmed removal at
  a time, stops at first failure (#1182).
- `sendFrame` registers the reply slot before the transport write (Windows BLE reply race)
  (#1028).
- One log line per contact removal on every path, with name, short key, favorite, path and
  radio; `0x8F`/`0x90` logged; auto-add settings logged at connect (#1170).

### Channels and history

- Every connect on every transport drops the previous radio's message windows, DMs and
  channel lists; saves write only changed messages (#1163).
- Slots record the channel key their history loaded under; a confirmed sync reloads a
  mismatched slot; history loads logged with radio, slot, channel, PSK fingerprint (#1163).
- Unanswered channel write waits for the re-read before "not confirmed"; Resync on the error
  and on Channels; Settings > Actions > Delete message history; Clear Chat deletes stored
  history (#1163).
- `_isChannelRepeat` requires the same timestamp second instead of a 30 s window (#1183).

### Location

- Radio record wins over stored values; newest advert sets location including none; 0,0
  unknown at parse; older advert ignored unless the applied one is >1 h ahead; Packet Path
  shows coordinate age (#1166).

### CLI

- `resolveCliSupport`: stock 1.18+ both on; Offband per advert tag `0x06` (local) / `0x07`
  (remote); no advert = off. Remote CLI permission switch gated on `0x07`. Local send without
  `0x06` refused before any frame. No Offband firmware release emits the tags yet (firmware
  #2213) (#1155).

### Diagnostics

- Every OS-reported BLE drop writes one WARN line: `disconnectReason` (read one microtask
  after the event), seconds since the last frame, app lifecycle state; "reason not available
  on <platform>" on Windows, Linux and web. `main.dart` logs lifecycle changes (#1186).

### Apple

- `PRODUCT_NAME` = Offband MeshCore on iOS and macOS; CI asserts both; `isiOSAppOnMac` notice
  once per version (#1140).
- macOS entitlement `files.user-selected.read-write` added; CI asserts it on the signed app
  (#1143).

### CI, tooling, docs

- App manual first pages + Android screenshots; docs-change dispatch to offband-site; Set
  Region Scope guide, screenshots redacted (#1145, #1148, #1232, #1236).
- `tools/play/play_release.py` and `play-publish.yml`; AAB provenance attestation in
  `release-signed.yml` (#1084, #1087, #1088).
- Fail-first test requirement for code changes (#1173).
- Release signing reads `OFFBAND_KEY_PROPERTIES` (#1161).
- Feature plan for log upload (#1190).

### Known issues

- #1121 Phone notifications Off can still notify.
- #1167 Contacts, including favorites, disappear with overwrite off; removals now logged.
- #1123 Factory reset leaves stale data for that radio on other devices.
- #1132 On firmware 1.7.0, boards with a display and no controllable LED still show the LED
  switch (needs the firmware tags).
- #1124 `_sendIndicatorSet` never clears its pending-write flag, so a stale read can overwrite
  a newer change.
- #1134 Position Reporting Interval reports success when the radio refuses it (T1000-E).
- #1187 No BLE disconnect reason on Windows, Linux and web.
- #1066 Two capability reads still use `FIRMWARE_VER_CODE`.
- #1230 Inbound DM duplicate suppression is untested and its window unsized.

## [1.8.0] - 2026-11-09

Production successor to 1.7.0. A channels release: message state keyed by channel identity
instead of slot, no hidden history, every channel write confirmed by the radio, the firmware
1.7.0 slot rules, plus radio-side settings over the `0xC5 0x1C` capability advert. Radio
sound, Display and LED, and rotation need Offband firmware 1.7.0 or newer. Database schema
unchanged (2).

### Upgrade notes

- First full sync purges history under channel keys the radio does not hold, plus pre-#194
  slot-index keys for empty slots. Runs only when the sync saw every slot device info
  reported, every slot confirmed, none erased, no write in flight, and at least one channel;
  every sync logs the result or the skip reason (#1128).
- Slot 0 reserved for Public on every firmware; on stock or older firmware one slot of 40 goes
  unused without Public. An existing non-Public occupant of slot 0 is left alone (#1117).
- 65 new UI strings, English-only in all 17 other locales; `untranslated.json` regenerated.
  One string retired (`channels_noFreeSlot`).

### Channels and message history

- Key change (hashtag rename or new private key) asks keep or delete. Applied once the radio
  confirms the clear. Keep runs `moveChannelHistory` (copy, verify, delete only copied rows,
  up to 3 passes; a blob-only old key moved onto rows first) plus `moveChannelNotifyMode`.
  Delete runs `deleteChannelHistory`. Failed move returns `historyNotMoved`, persistent. A key
  whose change could not land is spared from the purge until the connection ends. A different
  channel written over an occupied slot is settled by the next full sync, since firmware 1.7.0
  may move the occupant (#1128).
- Fail-closed channel sync: an unanswered slot is UNKNOWN, surfaced by a persistent Retry
  banner, never backfilled from the previous list; lookups and notify evaluation for it fail
  closed (suppress). Ingress barrier holds live channel traffic until the list is confirmed,
  keyed per radio, and re-holds frames for still-unconfirmed slots; pull-based frames are
  never dropped; raw-RX no longer matches the offline cache. Unread survives a sync only for
  the same PSK; identity changes listed in a dismissible notice. A sync with unconfirmed slots
  does not overwrite the last fully confirmed cache; a failed sync on a live link retries
  (#1062, #1064).
- In-memory conversation dropped and reloaded on a slot identity change; reassignment clears
  only legacy slot-index keys; `sendChannelMessage` refuses an unconfirmed slot with a
  persistent error; `_loadChannelMessages` merges messages that arrived during the read
  (#1063).
- Channel writes (`setChannel`, `deleteChannel`, `editChannel`) await OK/ERR via the generic
  ack queue with a 5 s timeout and return `ok`, `occupied`, `rejected`, `noReply` or
  `clearedNotAdded`; history cleared only after OK; key change is clear-then-add; success
  toasts only after OK, refusals persistent (#1026, #1025).
- Slot chosen at the write by `decideChannelSlot` / `allocateChannelSlotOrExplain`; refuses
  while syncing and when full (no more `return 0`); covers channels screen, QR share, community
  join (green toast only when written) and config import (`planChannelImport` requires
  `isSyncing`, skips with `channelsSyncing`). Syncs defer while a write is in flight; batches
  hold the guard; the last write runs one re-read (#1021, #1022, #1023, #1024, #1025).
- Firmware 1.7.0 slot rules: Public to slot 0, nothing else ever to slot 0; second Public
  refused on every path; Delete Public refused at the attempt; Public's key locked in Edit and
  refused on another channel; hashtag "public" (namesPublic rule) writes the real Public
  (#1117, #1029).
- Restore to radio: `planChannelRestore` places by identity (live keys skipped, Public to slot
  0, others to their remembered slot if free or erased and not 0, else lowest free, live slots
  never a destination, erased slots cleared first); every write awaits OK/ERR; reports the
  confirmed count and names what did not land; busy table refuses (#1060, #1117).
- Erased (`0xFF`) records and undecodable names refused from the wire and dropped at
  `loadCachedChannels`; a sync seeing an erased slot keeps the cache (#1060).
- Edit Channel: hashtag PSK read-only, copyable, re-derived on rename; non-hashtag or `##`
  names refused; community hashtag name and key read-only; Save refused when the slot's live
  occupant changed since the dialog opened (#1103).

### Radio settings

- `0xC5 0x1C` capability advert (TLV, `TAG_CONTINUE` bounded at 8 rounds, unknown tags kept
  and skipped) replaces device-info offset 87, which nothing reads now (#1094, #1095, #1096,
  #1097).
- Capability gates on caps bits, not `FIRMWARE_VER_CODE`: block list, caplog, packet hash and
  observer config (`OFFBAND_CONFIG_MIN_VER` deleted). Companion radio stats `>= 8` and region
  scope `>= 13` stay version-gated by owner ruling; removal tracked in #1066 (#1065).
- Radio per-channel notify over `0xC5 0x18/0x19` (unset, all, mentions, off), gated on caps2
  `0x80` and `TAG_CHAN_NOTIFY`, read on every completed sync, keyed by PSK, slot resolved at
  send time; independent of the phone setting, which is relabeled Phone notifications (#1068,
  #1060).
- Display mode and status LED (device-info bytes 86, 85) and rotation over `0xC5 0x1A/0x1B`
  gated on `TAG_DISPLAY_ROTATION` (#523, #1098). Display and LED gated independently on advert
  tags `0x04` TAG_DISPLAY_CONTROL and `0x05` TAG_LED_CONTROL, falling back to caps2 `0x04`
  when neither tag is advertised, the advert is refused, or it is not answered yet; each SET
  refused locally without its own capability; rotation SET gate unchanged. Client half of
  firmware #2069; the tags are on firmware-base, not in `offband-v1.7.0` (#1132).
- BLE pairing PIN: `CMD_SET_DEVICE_PIN` (37), read from device-info bytes 4..7, shown in plain
  text, 100000-999999 or 0 for the firmware default (#1100).
- Factory reset: `CMD_FACTORY_RESET` (51), no version floor. "Also delete this radio's data
  stored in the app" (default on) deletes every perRadio surface from `scoping_inventory.dart`
  when the reset is sent; no confirmation from the radio is possible. Failed delete shows a
  persistent banner (#1057, #1118).

### App

- Sponsor window: 3rd launch and 7 days, Not now 30 days, Sponsor 90 days, Never Show Again;
  hidden on iOS; test builds keyed by `GIT_SHA` show once per commit; five global
  `sponsor_prompt_*` prefs keys (#1129).
- App-only settings from the connect screen: App Settings, Debug (Share logs, logging switch,
  log viewers) and About without a radio; export failures persistent (#693, #1030).
- Bluetooth scan start failure shown persistently, with a Location-off message (#1033).
- Tile User-Agent `OffbandMeshCore (app.offband.meshcore; +https://offband.org)` (not on web);
  OSM credit on all six maps (#1111).
- Notify-mode saves, notify decisions and the slot lookup's source logged (#1122).
- Long menus scroll; links beside @mentions tappable (#1074, #1075, #1079).
- "Offband MeshCore" spelling in launcher, titles, strings, notifications, web; Windows
  `ProductName` unchanged so the data folder does not move (#1050).
- iOS: Google Play link, Donate and Experimental hidden; back arrow, edge swipe, keyboard
  dismiss; `ITSAppUsesNonExemptEncryption` false (#1043, #1048, #1051, #1052).

### Build and release

- First App Store release (iOS 1.7.0) went live 2026-11-09. The release `ios` job uploads
  1.8.0 to App Store Connect; submitting it for review is a manual step there (#200, #961).
- macOS build as a release asset (#1108), now Developer ID signed and notarized (#1109):
  `macos-signed.yml` (env `apple-macos`) builds, signs and submits on a Mac without waiting,
  `notary-wait` polls Apple on Linux for up to 340 minutes, `staple` runs on a Mac, and
  `macos-attach` adds `offband-macos.zip` to the published release. Not in `release`'s needs;
  an unnotarized app is never published.
- iOS signing toolchain, signed IPA, TestFlight upload, App Store review package (#958, #1012,
  #1013, #1014, #1016, #1017, #1019, #1037, #1038, #1039, #1040, #1041, #1044, #1045, #1046,
  #1047).
- Plan of record for Play publishing automation (#1077, #1091).
- Release texts gain `announcements/<version>.md`, the GitHub Discussions Announcements post
  (#1137).

### Known issues

- #1121 Phone notifications Off can still notify.
- #1123 Factory reset leaves stale data for that radio on other devices.
- #1132 On firmware 1.7.0, boards with a display and no controllable LED still show the LED
  switch (needs the firmware tags).
- #1124 `_sendIndicatorSet` never clears its pending-write flag, so a stale read can overwrite
  a newer change.
- #1028 A refused contact add shows as added; DMs fail silently after 8 s.
- #1134 Position Reporting Interval reports success when the radio refuses it (T1000-E).
- #1066 Two capability reads still use `FIRMWARE_VER_CODE`.

## [1.7.0] - 2026-10-26

Production successor to 1.6.0. A foundations release: per-message storage with a
one-way schema upgrade, radio-profile isolation, sync-is-truth contacts, custom contact
names, region scoping, a Settings restructure, and CLI for stock 1.18 companions.

### Storage (one-way upgrade, schema 1 to 2)

- History stored **one drift row per message** with a verified blob-to-rows
  migration; save cost no longer grows with history (#917, #920).
- Blob read-modify-write, DM save merges, and both delete paths moved **off the UI
  isolate** (#919).
- A newer schema is **refused loudly** instead of rewriting the version; the migration
  gate asserts a superset, so keys with extra rows no longer stay stuck (#943, #952).
- **Stale blob reclamation**: per-key migration timestamps, an automatic sweep after
  30 days, a durable audit of what it deleted, and **Clear Stale History Now** in App
  Settings > Storage that reports refusals (#962, #965, #966).
- Earlier versions cannot open a schema-2 database; disclosed in the release texts
  (#953).

### Radio-profile isolation (#853)

- Scoping inventory with a verdict gate, and repros of the remaining bleeds (#936).
- Path history and delivery observations per radio; dead `pending_messages` API
  removed (#937).
- Discovered contacts per radio (#754); a blank radio is no longer pre-blocked from
  another radio's list (#471); Blocked pane says "No radio connected" (#938).
- Storage scope keys cleared on an unexpected disconnect, closing the stale-read window
  (#939); full isolation matrix across a radio switch and a restart (#940).
- Channel notify modes scoped per radio, index fallback removed, set-and-back resets
  (#839, #848).

### Contacts

- **Sync is truth**: live adverts (0x8A, 0x88) feed discovery only; the persisted list
  comes from the radio's contact sync, with a debounced incremental reconcile when an
  advert matches the radio's auto-add policy (#838, #842, #850).
- **Custom Name**: `customName` over `receivedName`, kept off the wire and out of
  exports and contact shares, scoped per radio (#750).

### Region scoping (#812)

- Region model and name-derived transport key; flood-scope frames and anon-regions
  discovery, gated on `FIRMWARE_VER_CODE >= 13` (#813, #820, #821, #822).
- Discover Regions service and screen (#814, #825, #826); per-channel region-scope
  store, Set Region Scope action, and per-send scoping (#815, #829, #830, #831).
- Hardware fixes: searchable, path-aware repeater picker; corrected discovery request
  format, multi-hop reply path, firmware-estimate timeout, one auto-retry (#830, #836).

### Settings and badge parity (#975)

- Location is a top-level category and the only home for GPS (#977); Button actions in
  Node Settings, Buzzer and tones in Message Settings (#978).
- Over 0xC5, capability-gated: GPS mode and power-save interval (#969), event tones
  (#986), custom tunes with RTTTL order check and Fix order (#970), screen settings
  (#971, #987), channel tune codec (#981). Requires Offband firmware not yet released.
- Config import/export, GPX exports, and "Sync queued messages now" moved to Actions;
  Debug reordered (#902).

### CLI (stock 1.18 companions)

- Population classifier and capability-gate rework (#866, #875, #876, #877, #878,
  #880); stock 1.18.0 classified by frame shape, not version suffix (#946).
- Companion CLI codec (frame 66/29), local CLI service, and Device CLI console
  (#868, #881, #882, #883, #884).
- Remote CLI to companions: contact permission flag 0x10, role-based TXT type, command
  service generalized to companions, inbound type 3, CLI kept out of chat, console
  offered only on a 1.18 radio (#870, #887, #888, #889, #890, #891, #999).

### Bluetooth and stability

- Bounded, interruptible auto-reconnect: 5 attempts or 3 minutes, Stop ends it, a user
  connect wins; a connect waits for a disconnect still in progress (#996, #997).
- Windows: use-after-free crash on app close fixed (#989).
- ANR and exit-record capture via ApplicationExitInfo, shipped with the exported log
  (Android 11+) (#906, #910, #931).

### Fixes

- Channel hop counts decoded from the packed path-len byte, so 2- and 3-byte path
  hashes render the right hop count (#985).

### CI

- CI no longer reports a pass without running; Linux pinned to ubuntu-24.04 (#927,
  #929); docs-only changes short-circuit the required checks (#904, #905).

## [1.6.0] - 2026-10-05

First stable release of the 1.5.0 line and the production successor to 1.4.0. A large
feature release: a full contacts overhaul, stock-compatible config and identity
export/import, region radio presets, and contact-sync recovery, on top of the
1.5.0-beta.1 groundwork (Experimental section, CoreScope, About).

### Contacts

- A received contact-share on a channel renders an **Add Contact** card/chip (#610).
- **Share your contact into a channel** from a + picker (#611).
- **Contact QR**: show your contact as a QR and scan one to add (#629).
- **Add a contact by public key**, typed or pasted, or from a key alone with no
  advert (#627, #628).
- Parse and emit the **stock contact-share URI**, so contacts cross between Offband
  and stock MeshCore (#625, #626).
- A contact shows **how far its identity is confirmed** (#630).
- Add, view, or block a **channel sender** from an avatar tap or long-press
  (#565, #468).

### Config and identity portability

- **Stock-compatible config export and import** screens and services
  (#572, #573, #574, #575, #576).
- **Connector identity export/import**, with an auto-add hop limit (#578).

### Radio presets

- A **region-grouped preset picker** labeled by source, crediting Liam Cottle /
  MeshCore for the upstream presets (#727, #728, #729, #731).
- Apply a preset's path hash to a companion, observer, repeater, or room server
  (#730, #735, #649), with the picker in repeater and room-server settings (#734).

### Sync and reliability

- Detect a **short contact sync** and recover it with paced, capped re-syncs and
  by-key checks, with a banner reporting the recovered count and contacts confirmed
  gone (#762, #763, #764, #674).
- **Apply a remote radio setting temporarily** (tempradio) (#662).
- Manage a **sensor like a repeater** (#745).
- Composer byte-budget logging so a debug log can evidence the BLE composer issue
  anywhere (#793).

### Experimental and UX (from the 1.5.0-beta.1 groundwork)

- An **Experimental section** unlocked by a 7-tap on the Build row; disabling it
  clears every experimental toggle (#509, #553).
- **OKIMesh CoreScope** (Experimental): per-packet observer counts from OKIMesh's
  CoreScope service. Requires forthcoming Offband firmware and stays inert until
  then (#549, #550).
- An **About screen** in its own Settings category (#526, #527).
- Notifications moved from a bottom SnackBar to a **top toast** (#638).

### Bluetooth reliability

- The composer is no longer locked by an unreported BLE MTU: the negotiated MTU is now
  reported on Linux (#717) and Windows (via a vendored BLE plugin with live MTU
  updates) (#686), and the floor that locked it on web is lifted (#718). A link that
  truly cannot carry a message explains why instead of showing a dead field (#684).
- Bounded GATT-133 connect retry with human-readable errors (#698); an unconfirmed
  disconnect retries and warns instead of being swallowed (#697); leaked GATT handles
  are closed (#696).
- USB serial no longer drops bytes: mutexes initialize before the reader runs, and each
  callback drains fully (#710, #711).

### Fixes

- Delivered direct messages are no longer marked failed: send correlation adopts the
  radio's RESP_CODE_SENT ACK hash (#581).
- A short or unreadable contact sync never overwrites saved contacts, and a silent
  stream ends on its own (#671, #673, #672).
- Names are no longer truncated mid-codepoint on the wire (#636).
- Late repeater replies go to the app log, not the user's screen (#589).
- Add-contact failures and unknown channel-sender names surface instead of a dead tap
  (#565).
- CoreScope distinguishes not-found from unreachable (#678); web identity rebranded
  (#608).

### Known issues

- Windows BLE Disconnect can leave the radio held by the OS until replug (#688).

## [1.5.0-beta.1] - 2026-08-04

First beta of the 1.5.0 line, for the closed test track. Introduces an Experimental
section (with CoreScope), an About screen, and repeater CLI and broker fixes.

### Added

- **Experimental section**, unlocked by a hidden 7-tap on the Build row in settings.
  Disabling it clears all experimental toggles (#509, #553).
- **OKIMesh CoreScope integration (Experimental).** Query how many OKIMesh CoreScope
  observers heard each packet, over the 0xC6 protocol, with an observer/observations
  badge, adaptive polling with backoff, and tap / long-press to refresh (#549, #550).
  This is tied specifically to the OKIMesh CoreScope service, not a generic or
  self-hosted backend. Requires forthcoming Offband firmware (0xC6, cap2 bit and
  firmware ver code >= 22, tracked in #611); it stays inert on current firmware.
- **About screen** in its own top-level Settings category, with outbound links to
  the website, Play listing, and donate page (#526, #527).

### Fixed

- Repeater CLI: late replies are surfaced instead of discarded, commands get their
  own timeout budget, the armed timeout window is reported accurately, and a
  prefixed reply only completes the command that owns the prefix (#528, #529, #531,
  #532, #533).
- Broker: import never changes the broker enabled state, and a blank-field GET no
  longer leaks the echoed key line (#469, #470).
- Channel "Send Again" is gated on `repeatCount == 0` rather than sent status
  (#555).

## [1.4.0] - 2026-07-30

A follow-up to the 1.3.0 production launch: settings for headless devices, a
resend action for channel messages, and a batch of per-radio data-correctness
fixes.

### Added

- Button and buzzer settings for headless devices, capability-gated so they only
  appear on radios that report support (#483).
- "Send Again" resend on channel messages, with the direct-message resend action
  relabeled to match (#513).
- Device Info shows the second offband capabilities byte, so more capability bits
  are visible at a glance (#480).
- `@[name]` self-mention matching is now ASCII case-insensitive, so a mention
  matches regardless of case (#486).

### Fixed

- Block list is scoped per radio again: an accidental global block list was dropped,
  so blocking on one radio no longer leaks to another (#505, #506).
- Per-radio in-memory caches are cleared on reconnect, so data from a previously
  connected radio cannot linger into the next session (#472).
- Translation-model downloads retry transient 5xx errors with backoff instead of
  failing outright, and the backoff tracks actual elapsed time (#425).
- `@[name]` mentions are treated as a verbatim wire token (no stray trim), matching
  the reference contract (#497).
- Routed replies are sent at the contact's path-hash width instead of width 1
  (#495).

### Under the hood

- CI now guards against em-dash characters in `lib/` and `test/` (#464).

## [1.3.0] - 2026-07-30

The first Offband release published to the Google Play production track. A large
feature release on top of the 1.2.x line: cross-client reactions, Observer config
profiles, log and serial-capture export, a reorganized Settings screen, richer
path diagnostics, and a batch of reliability fixes.

### Reactions

- Incoming reactions now record **who** reacted, not just the tally, and a room's
  own reaction is no longer misattributed to the room name (#383).
- Emoji reactions from PocketMesh / MeshCore One are parsed and rendered instead
  of showing as raw token text; sending is unchanged (#380).

### Observer config profiles

- Import an Observer config profile from the federated catalog or a URL, preview a
  field-by-field diff against the current config, and apply it, with the wiring
  reachable from Observer settings (#404, #405, #406, #407).
- Profiles are defined by a YAML schema organized into capability sections; config
  fetches are cache-busted so a re-import never serves a stale copy
  (#402, #403, #456, #404).

### Diagnostics and export

- Share the App log and BLE log as a file: Save As on desktop, download on web,
  system share sheet on mobile, using the platform-standard share icon
  (#393, #427, #433, #396).
- New serial / boot-log capture screen under Debug: enable/disable/erase/status
  control, a chunked download protocol with reassembly, live status polling, and a
  "Reboot device" action for boot-log capture (#430, #428).
- The message Path screen now shows the path type, per-message SNR, and per-message
  RSSI read from the reserved RX fields (#438, #439).
- Device Info shows the running build identity (branch @ sha, build time) and the
  active radio data scope (#397, #295).

### Settings

- Settings categories reordered, with Observer moved above App Settings and the app
  debug-logging toggle moved into a Debug category (#271, #272, #273, #274).
- Per-channel notification mode is reachable from the channel ellipsis menu (#275).
- New keep-screen-awake setting (#269).
- The advert notification setting was renamed to plain language and a stale
  "Notifications" subtitle was dropped (#270, #276).

### Reliability and fixes

- Sending a max-length DM or channel message no longer wedges the send path: the
  size cap is MTU-aware and a failed write is recovered instead of stalling all
  further sends (#395).
- Live channel-change push (0x91) with debounce so a burst of changes coalesces
  into one re-sync instead of many (#429).
- A storage-init failure now surfaces a persistent warning instead of failing
  silently (#385).
- Desktop builds bundle their native-assets DLLs (sqlite3, llamadart) so they run
  on a clean machine, including on Linux (#445).
- Back-button behavior refined: Back pops out of a channel and only top-level tabs
  background the app; the dead top-level back arrow is hidden on a pinned desktop
  layout (#389, #390).
- Android warns when the app is under battery optimization and guides the user to
  exempt it, including from the scanner screen (#443).
- Send-side Smaz compression removed (phase 1), and a stable per-install client id
  is sent in CMD_APP_START (#420, #297).

### Storage

- Desktop (Windows/Linux): message history that was split across several older
  database files is now reunited. On launch, every discovered legacy store is
  unioned into the pinned database (messages by id, contacts by public key); source
  databases are never deleted, and a failed run leaves them intact and retries
  (#367, #370). Builds on the earlier fix that pins the desktop database to one
  fixed location (#363, #364).

## [1.2.2] - 2026-07-21

A follow-up to 1.2.1 that recovers desktop history left behind in other databases.

### Fixed

- Desktop (Windows/Linux): 1.2.1 pinned the database to one path but migrated only
  a single prior store. A user who had run several differently-built copies could
  have message history split across multiple databases, leaving the extras behind.
  On launch, every discovered legacy store is now unioned into the pinned database
  (messages by id, contacts by public key), so previously stranded history is
  brought back in. Source databases are never deleted; a store that cannot be read
  or is over a size guard is skipped and retried on a later launch, and a failed
  run leaves every source intact. Android, web, and macOS were unaffected
  (#367, #370).

## [1.2.1] - 2026-07-21

A patch fixing a desktop data-location bug in 1.2.0.

### Fixed

- Desktop (Windows/Linux): the drift / SQLite database was stored in a directory
  derived from the executable's build metadata, so a differently-built copy read
  a different, empty-looking database and history appeared missing. The database
  is now pinned to one fixed path (Windows `%APPDATA%\Offband MeshCore`; Linux
  likewise), and any existing database is migrated in on first launch via a safe
  SQLite `VACUUM INTO` snapshot, aborting cleanly on failure with the source left
  intact. Messages were never deleted. Android, web, and macOS were unaffected
  (#363, #364).

## [1.2.0] - 2026-07-21

A major uplift: the storage engine moved to a real database, the app got a new
navigation shell, and GIFs are now shareable across MeshCore clients. First
release cut end-to-end through CI (signed, all platforms).

### Storage

- **Bulk data (messages, contacts, channels, and more) now lives in a drift /
  SQLite database** instead of individual SharedPreferences entries. Existing
  data is **migrated automatically on first launch** and preserved, not
  discarded (#335, #355, #348).
- The database is stored in the app-support directory, so it is not caught up in
  OneDrive/Documents sync on desktop (#335).
- Message history is kept in full; only the in-memory window is bounded, so
  reopening a conversation no longer risks losing older messages (#343).
- Storage failures that used to fail silently now surface (#306, #333).

### Navigation

- **New app shell with a hamburger nav drawer that can be pinned open** (#292).
- The channel list lives in the drawer and is switchable from inside a channel;
  channels swap in place so a pinned panel stays put (#289).
- Map layer toggles moved into the nav panel; Disconnect and Settings moved into
  the panel footer (#291, #290).
- Contacts gained a prebuilt filter rail, including a Sensors type (#307, #308).
- Back-button behavior fixed: back now backgrounds the app instead of killing
  it, and no longer drops a user off a connected radio (#291).

### GIFs

- GIFs are now shared as a **Giphy URL** instead of the Offband-only `g:<code>`,
  so other MeshCore clients can open them (#282).
- Pasted Giphy / Tenor URLs render inline, behind a trusted-host allowlist
  (#283, #284).

### Other features

- Desktop window position and size are remembered across launches (#349).
- Reach a contact's settings from its long-press menu (#351).
- FEM LNA toggle in Radio Settings and Offband capabilities shown in Device Info,
  gated on firmware support (#304).
- Message arrival time (rxTime) is logged and persisted, distinct from the
  claimed send time (#285).

### Fixes

- You can no longer accidentally block your own node (#250).
- Path length decodes per the firmware contract (width-aware), and path
  diagnostics report units truthfully (#309, #298).
- Connecting no longer rewrites the entire preferences file per channel (#306).

### Under the hood

- Offband is now available as a web app at offband.app, and every release is
  built, signed, and published across Android, Windows, Linux, and web through CI.

## [1.1.2-rc.3] - 2026-07-17

Combined entry for rc.2 (versionCode 59) and rc.3 (versionCode 60). Both shipped
to the Play closed test with only a version bump; this backfills the changelog
they should have carried.

### Added
- Block / mute system: block a contact or a channel sender from contacts, DMs,
  discovery, or a channel message; blocked DMs and adverts are suppressed with a
  visible marker, and a name-only block promotes to the sender's public key on
  the next advert or DM and ages out after 30 days. Managed from Settings →
  Blocked. Synced to firmware on connect where the radio supports it (#168–#180,
  #172–#174, #169, #170).
- Per-channel notification modes: a 3-way selector (all / mentions / mute) on the
  Channels screen, applied at the notification gate and stored keyed to the
  channel PSK (#260, #261, #262).
- Path trace and topology: width-matched path tracing, a topology service and
  readout, RX ingestion, and a route-builder UX that groups hops by hash width
  rather than raw bytes (#150, #186, #156, #155, #224).
- Channel QR: share a channel as a scannable QR and scan one to add it, unified
  with the community scanner and using the reference-app format (#163).
- Own device public key is now full, selectable, and one-tap copyable (#234).
- Reply-to chip shown above a reply-gif, with inline `@[Name]` mention chips
  (#235).
- GPS refresh falls back to stock-firmware self-telemetry when the fork-specific
  query is unavailable, chosen by firmware capability (#123).
- Queue-sync diagnostics: a file log of queue-drain activity plus a manual
  force-drain action (#51).

### Fixed
- USB open no longer wedges ESP32-C6 boards: the DTR open pulse is gated by USB
  vendor ID, so it fires only for nRF52 reconnect and is skipped for chips it
  would reset into ROM download mode (#248).
- Outgoing DMs to a blocked contact are dropped at the send path (#252).
- Contact path-length byte decodes at the device's hash width instead of being
  read as a raw byte count (#224).
- Stale channel slot history is cleared on channel reassignment, and the message
  store's device-key scope is aligned (#193, #194).
- Enter selects the highlighted emoji or mention in autocomplete (#238).
- Manual path entry honors the configured path-hash width (#155).

### Changed
- The fork-only GPS query is gated on firmware capability, so stock and
  non-Offband radios degrade gracefully instead of erroring (#123, #144).

## [1.1.2-rc.1] - 2026-06-28

### Added
- Channel reply UX: replying focuses the composer, and one-click route-reply sends
  back along the path the message arrived on (#131, #106).
- Device Info shows the connected radio's firmware version and model, and logs them
  to the app log on connect (#134).
- GPS state query — when a GPS-capable radio (Offband firmware) has GPS enabled,
  read its live GPS state (detected / fix, coordinates, satellites) from
  Settings → Location (#135).

### Fixed
- BLE write flood (`recv_queue` / `send_queue` full) during sync on slower links:
  the per-minute GPS refresh no longer re-initializes the whole device each minute
  (which had been re-walking channels and re-draining messages) (#140).
- Repeater path-hash labels decode at the device's hash width, so multi-byte hashes
  render correctly (#115).

### Changed
- The fork-only GPS query (`0xC1`) is gated on firmware capability, so stock /
  non-Offband MeshCore radios are never sent a command they can't answer; the GPS
  status section is hidden on unsupported firmware (#144).

### Known issues
- The connect-time contact load can hang (red sync bar stuck) if a contact frame is
  lost — there's no timeout/watchdog yet (#86); reconnect to clear it.
- Companion message-sync may miss public history after a long offline gap (#91); a
  firmware-side fix is in progress.

## [1.1.2-beta.3] - 2026-06-24

### Added
- Diagnostic logging of the Observer broker-pool fetch lifecycle (request sent,
  header count, completed with N brokers + timing, or failed with the reason) to
  the shared log, so a Share-logs capture shows in plain text whether a pool load
  succeeds or stalls (#108).

## [1.1.2-beta.2] - 2026-06-24

### Fixed
- Observer broker pool no longer falsely reports "the device did not finish
  sending it" on large pools — the broker-list GET now uses an inactivity
  watchdog re-armed on each frame, so a pool that streams over several seconds
  completes instead of timing out at a fixed deadline (#103).

## [1.1.2-beta.1] - 2026-06-24

First public beta.

### Added
- Observer config + MQTT broker editor: field-at-a-time SET with enabled-last
  activation, honest enable/disable that verifies the device actually applied the
  change, and broker runtime-state + resolved-default hints (#80, #89, #93).
- Cross-platform file logging to a rotating file under the app support directory,
  with "Open logs folder" (desktop) / "Share logs" (mobile) on the log screen (#97).
- Friendlier repeater path-hash labels (#90).
- Self-contained Windows packaging that bundles the VC++ runtime so the zip runs on
  a clean machine (#96).

### Fixed
- Channel sync advances immediately on a device error instead of stalling on empty
  channel slots (#82).
- The BLE connect handshake retry is capped with backoff so it can't churn the
  connect or starve the contact-list load (#88).

### Known issues
- Companion message-sync may miss public history after a long offline gap (#91); a
  firmware-side fix is in progress.
- MQTT broker / Observer features require the firmware currently in review.

[1.1.2-rc.1]: https://github.com/OffbandMesh/meshcore-client/releases/tag/v1.1.2-rc.1
[1.1.2-beta.1]: https://github.com/OffbandMesh/meshcore-client/releases/tag/v1.1.2-beta.1
