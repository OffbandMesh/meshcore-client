# Feature PLAN: a DMs conversation list, with pending message requests on top

| | |
|---|---|
| **Feature** | [#1398](https://github.com/OffbandMesh/meshcore-client/issues/1398) |
| **Serves** | The recipient half of #1267 has nowhere to land. Owner, 2026-12-07: *"Having to go to Discovered contacts to find a new introduction is a workflow that's useless to users. How would they know?"* |
| **Status** | Draft. Approved when this PR merges. |
| **Owner** | @Strycher |
| **Last updated** | 2026-12-10 |

## At a glance
- **What:** a fourth destination, DMs, holding every Chat contact with message history, with pending message requests at the top of the same list. The unread dot moves here from Contacts.
- **Why:** the app has no conversation list at all. Contacts is a directory of every node the radio knows, repeaters and sensors included, that doubles as the only way into a chat. A message request has nowhere to land because DMs have nowhere to land, so today it surfaces as a node called `intro-4F1A27` in Discovered Contacts with nothing saying a message is behind it.
- **How:** a new destination in the bottom bar, a list built from the message store and the existing unread counts, and request rows driven by firmware's `0x23` INTRO_INBOUND frame rather than inferred from a synthetic advert.
- **Done when:** on hardware, Android and Windows both, a request from another radio appears by name in DMs without hunting, Accept releases the held message, Decline refuses it, and the conversation list shows every DM thread with its unread count while Contacts shows none.

## 1. Diagnosis
Verified against client `dev` at `24b77caa`, 2026-12-10.

| # | Finding | Evidence |
|---|---|---|
| D1 | There is no conversation list. The only route into a DM is tapping a node in Contacts, which lists repeaters, room servers and sensors alongside people | `lib/screens/contacts_screen.dart`; `docs/user/guides/contacts-and-messages.md` |
| D2 | A held introduction reaches the user as one more node in Discovered Contacts, two taps off the menu, with no indication a message waits behind it or that adding the node releases it | `lib/screens/discovery_screen.dart:241`; owner's report, 2026-12-07 |
| D3 | The name shown for such a node is the radio's placeholder, built from the sender's key. The bytes `69 6e 74 72 6f 2d 34 46 31 41 32 37` ("intro-4F1A27") arrive in the advert push name field; no `intro-` string exists in the client | `debug_logs/2026-12-07 OB-UQGWF T1KE2/offband.log`; `grep -r "intro-" lib/` is empty |
| D4 | The bottom bar is the **only** view switcher. The left drawer holds the pin control, whatever the active screen passes as content, and the Disconnect and Settings footer. It has no switcher, so #102's locked design was never built in that respect | `lib/widgets/quick_switch_bar.dart`; `lib/widgets/app_shell.dart:243-312`; `drawerContent:` is `ChannelDrawerList`, `ContactFilterRail`, `MapLayerPanel` |
| D5 | Contacts carries the unread dot for DMs today, and the counts already exist per contact and in total | `quick_switch_bar.dart:53-62`; `getUnreadCountForContactKey`, `getTotalContactsUnreadCount` |
| D6 | The sender's own states, awaiting acceptance and not accepted, are only visible inside an open chat. There is no surface that lists them | #1267, merged in #1395 |

## 2. Scope

**In:** a DMs destination in the bottom bar; the drawer showing the DM list when DMs is active; a conversation list of Chat contacts with message history, newest first, with preview and unread count; pending request rows at the top, by name, with Accept and Decline; moving the unread dot off Contacts.

**Out:** any change to what Contacts lists; channel conversations, which stay in Channels; the recipient-side `dm.intro` off/ask/auto setting (#1390); search and filter beyond what Contacts already has; new message states, which #1267 shipped; on-device accept, which is firmware's #1770.

## 3. Decisions (owner, 2026-12-07 and 2026-12-08)

| # | Decision |
|---|---|
| 1 | The unread dot **moves** to DMs. Contacts loses it and goes back to being a directory |
| 2 | **Four** destinations. Contacts keeps its place |
| 3 | The list holds every **Chat** contact with message history. Not a full node list |
| 4 | Requests sit at the **top of the same list**, visually distinct, not in a section of their own (mine, stated 2026-12-07, reversible) |
| 5 | Plans are required for a Feature. This document exists because the plan was first written into an issue body, which was a shortcut (owner, 2026-12-08) |

**No navigation decision is open.** An earlier draft offered three options for where a DMs destination goes, on the mistaken belief that the drawer had its own switcher (D4). It does not. DMs is the fourth bottom button, and the drawer shows the DM list when DMs is active, exactly as it shows the channel list in Channels.

## 4. What firmware gives us, and what it costs

Request rows are driven by **`0x23` INTRO_INBOUND**, from firmware Epic F ([OffbandMesh/meshcore-firmware#2490](https://github.com/OffbandMesh/meshcore-firmware/issues/2490), task F2 #2494, plan section 3c). The client parse is **#1401**.

```
[0xC5][0x23][pubkey:32][held][name_len][name]      who is waiting, and how many
[0xC5][0x23][32 x 0x00][0][0]                      end of sweep
```

That changes three things in our favour:

- **The sender's real name arrives, signed.** `intro-XXYYZZ` only appears when the radio has forgotten the sender. D3's problem is solved by the format, not by anything here.
- **We stop inferring.** No reading requests out of Discovered Contacts, and no synthetic advert to interpret.
- **A count, and a clear signal.** `held` > 0 is how many wait; `held` = 0 clears the row.

It costs one obligation, which #1401 owns: on the `0x1F` echo with `signal=1`, mark every shown request unconfirmed, confirm per frame, and drop the remainder at the end marker.

### The name is signed, not verified

The signature proves the key owns the name. It does not make the name true. So a request row renders an attacker-chosen string next to an **Accept** button whose effect is to add that stranger to the user's contacts and release their message. This sharpens #645 (a contact card shows an attacker-chosen name with no key context) and #751 (display names are not unique or verifiable).

**Requirement, not a preference:** a request row carries key context beside the name, never the name alone, and its copy does not imply the name was checked.

### Two facts, not decisions

- **Revoke reasons 4 and 5 can no longer be sent**, because those messages are never decrypted, so there is no ACK for a revoke to carry. The app has copy for both that is now unreachable; it stays, since the values remain reserved, and is marked to skip translation. Owner, 2026-12-08: silence is an acceptable outcome and both are legitimate silent drops. Not a decision for this Feature.
- **Toward a Keymind Cascade recipient there is no awaiting-acceptance state**, so a message shows failed while Keymind holds it. The owner's ruling, 2026-12-08: their gap can stay theirs and still be fixed for Offband interop. The fix is firmware telling the client a `DMR1` arrived (their choice 9), which has been put to them. Until then this Feature shows today's states for that case and claims nothing it cannot know.

## 5. Deliverables, in order

| Epic | What | Testable without firmware? |
|---|---|---|
| **E1 · The list** | The DMs destination, the conversation list, the drawer content, the unread dot moving off Contacts | **Yes.** Ships and verifies on any radio, including stock |
| **E2 · Request rows** | Rows at the top from `0x23`, by name with key context, Accept wired to the existing contact add and Decline to `0x22`. Depends on #1401 | No. Needs firmware Epic F flashed |
| **E3 · Integration Testing** | Two Offband radios plus a Keymind radio, `ask` and `auto`, accept and decline, Android and Windows | No |

E1 first on purpose: it is the part that fixes D1 for every user on every radio, and it does not wait on firmware.

## 6. Can't-tell branches

| Branch | What it does |
|---|---|
| A `0x23` arrives from a radio that does not advertise tag `0x09` | **Stop.** Ignored, with a log line naming the gate |
| A sweep's end marker never arrives, because the link dropped | **Stop.** Unconfirmed state is discarded on disconnect; the next connection's sweep is fresh truth |
| `held` is a value we did not receive, or a name is longer than 31 bytes | **Stop.** Render only what arrived; never synthesise a count or truncate silently |
| A request's key matches no contact and no held entry we know of | **Stop.** Shown as a request with key context only, never invented into a contact |

No fail-open branch, so no fail-open grant is needed.

## 7. Grant terms

```grant-terms
{
  "epic_chain": [1398],
  "chain": true,
  "verification": { "mode": "owner" },
  "merge": { "budget": 2, "basis": "One PR for E1, which stands alone on any radio, and one for E2 once firmware Epic F is flashed. E3 is the owner's hardware verification and merges nothing." },
  "flash": null,
  "reset": null,
  "expires_after_hours": 168
}
```

`expires_after_hours` basis: E1 is a destination plus a list built from state that already exists, at interactive pace around the owner's day job; E2 waits on a firmware Epic that is not merged. 168h is the maximum and beats a re-mint mid-chain. The client never flashes a radio, so `flash` and `reset` are null.

## 8. Risks

| Risk | Handling |
|---|---|
| #102's locked design supersedes the bottom bar with a drawer switcher that was never built. A fourth button is work that design would later move | Named, not resolved here. The button is cheap to move and the list is the durable part. #102 gains a pointer to this Feature |
| Two surfaces could disagree about unread | The dot moves rather than duplicating, per decision 1. One source, `getTotalContactsUnreadCount`, renamed to match its new home |
| E2's Accept rests on accept-equals-contact-add, which is the firmware session's written statement and not something this repo has tested | E2 does not start until a flashed radio proves it. Recorded as the first thing E2 checks |

## 9. Your choices

| # | Question | Option A | Option B | Rec. | Your choice |
|---|---|---|---|---|---|
| 1 | The 24-hour timeout's wording. Firmware's plan section 3a says the client should present it as **not accepted (expired)**. The client as merged says "Not accepted. They may not have seen the request." and claims no reason | Keep ours: a timeout knows nothing about why | Adopt theirs: both sides use the same hold time, so when our timer fires the recipient's hold has expired too | ⭐ B | |
| 2 | Where the DM list's drawer content goes | A filter rail like Contacts has | Nothing, an empty drawer in DMs | ⭐ A | |

## 10. Done when

- A request from another radio appears in DMs, by name, with key context, without the user hunting for it.
- Accept releases the held message and it arrives; Decline refuses it and the sender is told.
- The conversation list shows every DM thread with its unread count, newest first.
- The unread dot is on DMs and no longer on Contacts.
- A radio with no introduction support shows the list and no request rows, with no new frames sent.
- Verified on hardware on Android and Windows, with the owner's sign-off on E3.
