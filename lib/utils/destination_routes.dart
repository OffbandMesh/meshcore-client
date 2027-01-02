import 'package:flutter/material.dart';

import '../screens/channels_screen.dart';
import '../screens/contacts_screen.dart';
import '../screens/dms_screen.dart';
import '../screens/map_screen.dart';
import '../widgets/app_destination.dart';
import 'route_transitions.dart';

/// The screen a destination names.
///
/// Six screens each carried their own switch from a tab number to a screen,
/// which is where the order went to rot: moving a tab meant editing every one
/// of them correctly. It lives here once now (#1467).
///
/// Kept apart from `route_transitions.dart`, which is a plain transition
/// builder with no idea what a screen is. This file is app-level routing and
/// imports the screens, so the two should not share a home.
Widget screenForDestination(AppDestination destination) =>
    switch (destination) {
      AppDestination.dms => const DmsScreen(),
      AppDestination.channels => const ChannelsScreen(),
      AppDestination.contacts => const ContactsScreen(),
      AppDestination.map => const MapScreen(),
    };

/// Replaces the current screen with [destination]'s.
void quickSwitchTo(BuildContext context, AppDestination destination) {
  Navigator.pushReplacement(
    context,
    buildQuickSwitchRoute(screenForDestination(destination)),
  );
}
