import 'package:material_ui/material_ui.dart';

import '../models/ride.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/spacing.dart';
import 'price_badge.dart';
import 'seats_indicator.dart';

/// Small ride card used in the 2-column GridView (Saved rides screen).
///
/// Stateless: it renders the [Ride] it is given and forwards tap gestures to
/// the parent screen, which owns the navigation. The whole card is ONE
/// screen-reader element, so its label summarises route, time, price and seats
/// just like the big board card.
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

  /// Whether the ride is bookmarked (shows the small bookmark mark).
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
      '${Formatters.seats(ride.seatsAvailable)} left'
      '${isSaved ? ', saved' : ''}';

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    return Semantics(
      label: _semanticLabel,
      button: true,
      excludeSemantics: true,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            ride.origin,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                          ),
                          child: Icon(
                            Icons.arrow_forward,
                            size: 12,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            ride.destination,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: text.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            '${Formatters.relativeDate(ride.departureTime)} · '
                            '${Formatters.time(ride.departureTime)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (isSaved) ...<Widget>[
                          const SizedBox(width: AppSpacing.xs),
                          Icon(
                            Icons.bookmark,
                            size: 14,
                            color: colors.primary,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                // Wrap, not Row: at 2x text scale the price + seat pill need
                // more width than a compact card has, and wrapping keeps both
                // readable instead of clipping one of them.
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    PriceBadge(price: ride.pricePerSeat, compact: true),
                    SeatsIndicator(seats: ride.seatsAvailable, compact: true),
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
