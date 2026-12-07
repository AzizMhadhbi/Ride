import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// A single star followed by the numeric rating, e.g. "★ 4.8".
///
/// Stateless: a pure function of the [rating] it receives. The number is
/// always printed next to the star, so the score never depends on colour or on
/// counting icons (PRD accessibility rule). The name is kept from the earlier
/// five-star version because every caller already imports it.
class RatingStars extends StatelessWidget {
  const RatingStars({super.key, required this.rating, this.size = 14});

  /// Rating between 0.0 and 5.0.
  final double rating;

  /// Diameter of the star.
  final double size;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    return Semantics(
      label: 'Rating ${Formatters.rating(rating)} out of 5',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.star_rounded, size: size, color: colors.primary),
          const SizedBox(width: 2),
          Text(
            Formatters.rating(rating),
            maxLines: 1,
            style: text.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
              fontFeatures: AppTheme.tabularFigures,
            ),
          ),
        ],
      ),
    );
  }
}
