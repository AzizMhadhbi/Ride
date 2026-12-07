import 'package:material_ui/material_ui.dart';

import '../models/driver.dart';
import '../utils/app_strings.dart';
import 'rating_stars.dart';

/// One driver line: avatar + name + university + rating + verified badge.
///
/// Stateless: it renders a [Driver] object it is given and never changes it.
class DriverTile extends StatelessWidget {
  const DriverTile({super.key, required this.driver, this.avatarSize = 48});

  /// Driver to display.
  final Driver driver;

  /// Width/height of the square avatar.
  final double avatarSize;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    return Row(
      children: <Widget>[
        // Image.asset with an errorBuilder: if a PNG is missing the widget
        // falls back to an icon instead of throwing an exception.
        ClipRRect(
          borderRadius: BorderRadius.circular(avatarSize / 2),
          child: Image.asset(
            driver.avatarAsset,
            width: avatarSize,
            height: avatarSize,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => ColoredBox(
              color: colors.secondaryContainer,
              child: SizedBox(
                width: avatarSize,
                height: avatarSize,
                child: Icon(Icons.person, color: colors.onSecondaryContainer),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      driver.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  // Verified badge = icon (a shape, not only a colour) with an
                  // accessibility label.
                  if (driver.isVerified)
                    Icon(
                      Icons.verified,
                      size: 16,
                      color: colors.primary,
                      semanticLabel: AppStrings.verified,
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                driver.university,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        RatingStars(rating: driver.rating),
      ],
    );
  }
}
