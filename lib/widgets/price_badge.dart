import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Stadium-shaped saffron price badge, e.g. "12 TND".
///
/// Stateless: presentational only. Saffron is reserved for the price, the one
/// primary action of a screen and the "last seat" warning; it is therefore
/// always paired with the dark [AppTheme.textPrimary] for a 8.7:1 contrast.
class PriceBadge extends StatelessWidget {
  const PriceBadge({super.key, required this.price, this.compact = false});

  /// Price per seat in TND.
  final double price;

  /// Uses smaller padding and type for the compact cards.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final TextStyle? style = (compact ? text.labelMedium : text.labelLarge)
        ?.copyWith(
      color: AppTheme.textPrimary,
      fontWeight: FontWeight.w700,
      fontFeatures: AppTheme.tabularFigures,
    );

    return Semantics(
      label: Formatters.price(price),
      child: Container(
        padding: compact
            ? const EdgeInsets.symmetric(horizontal: 8, vertical: 2)
            : const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: const ShapeDecoration(
          color: AppTheme.saffron,
          shape: StadiumBorder(),
        ),
        child: Text(
          Formatters.price(price),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
      ),
    );
  }
}
