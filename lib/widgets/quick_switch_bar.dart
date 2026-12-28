import 'package:flutter/material.dart';
import '../l10n/l10n.dart';
import 'app_destination.dart';

/// The bottom bar is the app's ONLY view switcher. The left drawer has no
/// switcher of its own: it shows whatever the active screen hands it (the
/// channel list, the contact filter rail, the map layers). #102's locked design
/// would eventually move switching into the drawer; it has not, so a new
/// destination belongs here. (#1406)
class QuickSwitchBar extends StatelessWidget {
  final AppDestination selected;
  final ValueChanged<AppDestination> onDestinationSelected;

  /// Unread DMs. The dot lives here now, not on Contacts: the owner's decision
  /// of 2026-12-07, because Contacts goes back to being a node directory and a
  /// dot on both would light two tabs for one message. (#1406)
  final int dmsUnreadCount;
  final int channelsUnreadCount;

  const QuickSwitchBar({
    super.key,
    required this.selected,
    required this.onDestinationSelected,
    this.dmsUnreadCount = 0,
    this.channelsUnreadCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final labelStyle = theme.textTheme.labelMedium ?? const TextStyle();

    // A plain opaque bar. The frosted BackdropFilter it replaced had nothing
    // drawn behind it, so it only showed as a glow where its blur sampled the
    // content above its top edge, such as the map. (#1274)
    return NavigationBarTheme(
      data: NavigationBarThemeData(
        indicatorColor: colorScheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return labelStyle.copyWith(
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? colorScheme.onPrimaryContainer
                : colorScheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected
                ? colorScheme.onPrimaryContainer
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      child: NavigationBar(
        height: 60,
        selectedIndex: AppDestination.values.indexOf(selected),
        onDestinationSelected: (index) =>
            onDestinationSelected(AppDestination.values[index]),
        destinations: [
          for (final destination in AppDestination.values)
            _destinationFor(context, destination),
        ],
      ),
    );
  }

  /// One entry per destination, so the bar cannot drift out of step with the
  /// order the enum declares.
  NavigationDestination _destinationFor(
    BuildContext context,
    AppDestination destination,
  ) {
    switch (destination) {
      case AppDestination.dms:
        return NavigationDestination(
          icon: _buildIconWithBadge(
            const Icon(Icons.chat_bubble_outline),
            dmsUnreadCount,
          ),
          selectedIcon: _buildIconWithBadge(
            const Icon(Icons.chat_bubble),
            dmsUnreadCount,
          ),
          label: context.l10n.nav_dms,
        );
      case AppDestination.channels:
        return NavigationDestination(
          icon: _buildIconWithBadge(const Icon(Icons.tag), channelsUnreadCount),
          selectedIcon: _buildIconWithBadge(
            const Icon(Icons.tag),
            channelsUnreadCount,
          ),
          label: context.l10n.nav_channels,
        );
      case AppDestination.contacts:
        return NavigationDestination(
          icon: const Icon(Icons.people_outline),
          selectedIcon: const Icon(Icons.people),
          label: context.l10n.nav_contacts,
        );
      case AppDestination.map:
        return NavigationDestination(
          icon: const Icon(Icons.map_outlined),
          selectedIcon: const Icon(Icons.map),
          label: context.l10n.nav_map,
        );
    }
  }

  Widget _buildIconWithBadge(Icon icon, int count) {
    if (count <= 0) return icon;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        icon,
        Positioned(
          right: -2,
          top: -2,
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Colors.redAccent,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}
