/// The `0xC5` sub-code reporting a DM the radio sent as an introduction and is
/// now holding until the recipient accepts the sender as a contact.
///
/// Client half of firmware #2327, epic
/// [#1267](https://github.com/OffbandMesh/meshcore-client/issues/1267), task
/// #1384. The owner's ruling was option B with a capability split: the state
/// and this signal exist only between Offband parts, and a non-Offband radio
/// keeps today's behaviour exactly. That is why this is a `0xC5` sub-code under
/// an existing caps bit rather than a change to a shared frame, and it is what
/// makes #2327's "a stock client keeps working unchanged" hold by construction.
library;

/// **Unassigned, and deliberately not guessed.**
///
/// Sub-code allocation is merge-ordered on the firmware side, so a number taken
/// from a plan draft or from a mail thread can collide with whatever merges
/// first. It is being assigned on the firmware branch and comes to us from the
/// merged header.
///
/// Null is not a placeholder waiting for a guess: while it is null the `0xC5`
/// dispatcher never offers a frame to this sub-code, so no real frame can be
/// misread as a held-introduction report. Assigning the real number is the only
/// change needed to turn the path on, and nothing else in the epic waits on it.
const int? offbandUiDmIntroHeld = null;

/// Whether [subCode] is the held-introduction report.
///
/// False while [offbandUiDmIntroHeld] is unassigned, which keeps every real
/// frame away from a parser whose payload layout is not fixed yet.
bool isDmIntroHeldSubCode(int subCode) {
  final assigned = offbandUiDmIntroHeld;
  return assigned != null && subCode == assigned;
}
