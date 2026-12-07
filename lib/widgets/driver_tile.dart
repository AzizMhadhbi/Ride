import 'package:material_ui/material_ui.dart';

import '../models/driver.dart';
import '../utils/app_strings.dart';
import 'driver_avatar.dart';
import 'rating_stars.dart';

/// One driver line: avatar + name + university + rating + verified badge.
///
/// Stateless: it renders a [Driver] object it is given and never changes it.
/// The avatar itself falls back to deterministic initials when the bundled
/// photo is missing, so no ride ever shows an empty person circle.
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
        DriverAvatar(driver: driver, size: avatarSize),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Flexible(
                    child: Text(
                      driver.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  // Verified badge = icon (a shape, not only a colour) with a
                  // screen-reader label saying what it means.
                  if (driver.isVerified) ...<Widget>[
                    const SizedBox(width: 4),
                    Icon(
                      Icons.verified,
                      size: 16,
                      color: colors.primary,
                      semanticLabel: AppStrings.verifiedDriver,
                    ),
                  ],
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
