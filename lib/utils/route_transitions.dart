import 'package:flutter/material.dart';

import '../screens/channels_screen.dart';
import '../screens/contacts_screen.dart';
import '../screens/dms_screen.dart';
import '../screens/map_screen.dart';
import '../widgets/app_destination.dart';

Route<T> buildQuickSwitchRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionDuration: const Duration(milliseconds: 220),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.02, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Replaces the current screen with the one [destination] names.
///
/// Six screens each carried their own switch from a tab number to a screen,
/// which is where the order went to rot: moving a tab meant editing every one
/// of them correctly and hoping none was missed. The mapping lives here once
/// now, and a screen keeps only the special case for its own tab (#1467).
void quickSwitchTo(BuildContext context, AppDestination destination) {
  Navigator.pushReplacement(
    context,
    buildQuickSwitchRoute(switch (destination) {
      AppDestination.dms => const DmsScreen(),
      AppDestination.channels => const ChannelsScreen(),
      AppDestination.contacts => const ContactsScreen(),
      AppDestination.map => const MapScreen(),
    }),
  );
}
