/// The views the bottom bar switches between, in the order it shows them.
///
/// Declaration order is the bar order, and it is the only place that order
/// is written down. It used to live as a bare integer in every screen and in
/// the tests, so moving a tab meant editing a dozen numbers correctly and
/// hoping nothing was missed (#1467).
///
/// DMs and Channels carry unread badges, so they sit together: the two
/// things that light up should be neighbours. Contacts and the map are
/// places you go on purpose, to the right of the traffic.
enum AppDestination { dms, channels, contacts, map }
