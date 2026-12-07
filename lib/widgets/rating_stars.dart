import 'package:material_ui/material_ui.dart';

import '../utils/formatters.dart';

/// 5-star row plus the numeric rating.
///
/// Stateless: it is a pure function of the [rating] it receives.
/// The number is ALWAYS printed next to the stars, so the score is never
/// communicated through colour alone (accessibility rule of the PRD).
class RatingStars extends StatelessWidget {
  const RatingStars({super.key, required this.rating, this.size = 16});

  /// Rating between 0.0 and 5.0.
  final double rating;

  /// Diameter of a single star.
  final double size;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    // round() then clamp() so 4.7 -> 5 stars and 5.3 -> 5 stars.
    final int filledStars = rating.round().clamp(0, 5).toInt();

    return Semantics(
      label: 'Rating ${Formatters.rating(rating)} out of 5',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int i = 0; i < 5; i++)
            Icon(
              i < filledStars ? Icons.star : Icons.star_border,
              size: size,
              color: i < filledStars ? Colors.amber : colors.outline,
            ),
          const SizedBox(width: 4),
          Text(
            Formatters.rating(rating),
            style: text.labelMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
