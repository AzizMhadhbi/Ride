import 'package:material_ui/material_ui.dart';

import '../models/ride.dart';
import '../theme/app_theme.dart';
import '../utils/app_strings.dart';
import '../utils/formatters.dart';
import 'price_badge.dart';

/// Small ride card used in a 2-column GridView (Saved rides screen).
///
/// Stateless: it renders the [Ride] it is given and forwards tap gestures to
/// the parent screen, which owns the navigation.
class CompactRideCard extends StatelessWidget {
  const CompactRideCard({
    super.key,
    required this.ride,
    required this.isSaved,
    this.onTap,
    this.onLongPress,
  });

  /// Ride to display.
  final Ride ride;

  /// Whether the ride is bookmarked (shows the filled heart).
  final bool isSaved;

  /// Opens the detail screen.
  final VoidCallback? onTap;

  /// Removes the ride from the saved list.
  final VoidCallback? onLongPress;

  /// Accessibility summary read by TalkBack / VoiceOver instead of the
  /// individual texts (the card is announced as ONE element).
  String get _semanticLabel =>
      'Ride from ${ride.origin} to ${ride.destination}, '
      '${Formatters.relativeDate(ride.departureTime)} at '
      '${Formatters.time(ride.departureTime)}, '
      '${Formatters.price(ride.pricePerSeat)} per seat, '
      '${Formatters.seats(ride.seatsAvailable)} left, saved';

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    return Semantics(
      label: _semanticLabel,
      button: true,
      child: Card(
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(AppTheme.radius),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        ride.routeLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (isSaved)
                      Icon(
                        Icons.favorite,
                        size: 16,
                        color: colors.error,
                        semanticLabel: AppStrings.savedMsg,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${Formatters.relativeDate(ride.departureTime)} · '
                  '${Formatters.time(ride.departureTime)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    PriceBadge(price: ride.pricePerSeat, compact: true),
                    Text(
                      Formatters.seats(ride.seatsAvailable),
                      style: text.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
