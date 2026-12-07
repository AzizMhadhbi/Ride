import 'package:material_ui/material_ui.dart';

import '../utils/formatters.dart';

/// Rounded price pill, e.g. "12 TND".
///
/// Stateless: presentational only. The colour comes from the theme, so it
/// automatically adapts to dark mode and keeps a readable contrast.
class PriceBadge extends StatelessWidget {
  const PriceBadge({super.key, required this.price, this.compact = false});

  /// Price per seat in TND.
  final double price;

  /// Uses a smaller padding/padding for the grid cards.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Container(
      padding: compact
          ? const EdgeInsets.symmetric(horizontal: 8, vertical: 2)
          : const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        Formatters.price(price),
        style: TextStyle(
          color: colors.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
