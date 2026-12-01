import 'package:flutter/material.dart';

/// The bar behind every chat composer: the surface colour with a soft shadow
/// above it, the same in direct and channel chat. (#1276)
BoxDecoration composerDecoration(BuildContext context) => BoxDecoration(
  color: Theme.of(context).colorScheme.surface,
  boxShadow: [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.1),
      blurRadius: 4,
      offset: const Offset(0, -2),
    ),
  ],
);
