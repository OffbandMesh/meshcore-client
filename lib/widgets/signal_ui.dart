import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

class SignalUi {
  final IconData icon;
  final Color color;

  const SignalUi({required this.icon, required this.color});
}

/// Signal glyph for "no reading", from the same family as the tiers.
const IconData signalNoReadingIcon = Symbols.signal_cellular_off;

/// One triangle glyph per tier, all from the same family, so the level reads
/// from the shape alone and never switches between triangles and bars. (#1273)
SignalUi signalUiForStrengthTier(int tier) {
  switch (tier) {
    case 0:
      return const SignalUi(
        icon: Symbols.signal_cellular_4_bar,
        color: Colors.green,
      );
    case 1:
      return const SignalUi(
        icon: Symbols.signal_cellular_3_bar,
        color: Colors.lightGreen,
      );
    case 2:
      return const SignalUi(
        icon: Symbols.signal_cellular_2_bar,
        color: Colors.amber,
      );
    case 3:
      return const SignalUi(
        icon: Symbols.signal_cellular_1_bar,
        color: Colors.orange,
      );
    default:
      return const SignalUi(
        icon: Symbols.signal_cellular_0_bar,
        color: Colors.red,
      );
  }
}

/// A signal glyph. Symbols are outlined unless filled, and the bars inside the
/// triangle only read when filled.
class SignalIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double? size;

  const SignalIcon(this.icon, {super.key, required this.color, this.size});

  @override
  Widget build(BuildContext context) =>
      Icon(icon, color: color, size: size, fill: 1);
}
