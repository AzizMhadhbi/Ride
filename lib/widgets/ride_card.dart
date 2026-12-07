import 'package:material_ui/material_ui.dart';

import '../models/ride.dart';
import '../theme/app_theme.dart';
import '../utils/app_strings.dart';
import '../utils/formatters.dart';
import 'amenity_chip.dart';
import 'price_badge.dart';
import 'rating_stars.dart';

/// The main ride card shown in the HomeScreen list.
///
/// Stateless: it renders a [Ride] plus a few flags and forwards every gesture
/// (tap / long-press / double-tap) to the parent screen through callbacks, so
/// the parent keeps full control of the behaviour.
class RideCard extends StatelessWidget {
  const RideCard({
    super.key,
    required this.ride,
    required this.isSaved,
    required this.showHeartOverlay,
    this.onTap,
    this.onLongPress,
    this.onDoubleTap,
  });

  /// Ride to display.
  final Ride ride;

  /// `true` when the ride is bookmarked (filled heart in the corner).
  final bool isSaved;

  /// `true` while the quick-save heart animation is playing.
  final bool showHeartOverlay;

  /// Opens the detail screen.
  final VoidCallback? onTap;

  /// Toggles the bookmark.
  final VoidCallback? onLongPress;

  /// Quick-save with the animated heart.
  final VoidCallback? onDoubleTap;

  /// Accessibility summary read by TalkBack / VoiceOver instead of the
  /// individual texts (the card is announced as ONE element).
  String get _semanticLabel =>
      'Ride from ${ride.origin} to ${ride.destination}, '
      '${Formatters.relativeDate(ride.departureTime)} at '
      '${Formatters.time(ride.departureTime)}, '
      '${Formatters.price(ride.pricePerSeat)} per seat, '
      '${Formatters.seats(ride.seatsAvailable)} left, '
      'driver ${ride.driver.name}'
      '${isSaved ? ', saved' : ''}';

  /// Only the options that are actually active are shown as chips.
  List<Widget> _amenities(ColorScheme colors) {
    final List<Widget> chips = <Widget>[];
    if (ride.allowsLuggage) {
      chips.add(const AmenityChip(
        icon: Icons.luggage,
        label: AppStrings.luggage,
        highlighted: true,
      ));
    }
    if (ride.womenOnly) {
      chips.add(const AmenityChip(
        icon: Icons.female,
        label: AppStrings.womenOnly,
        highlighted: true,
      ));
    }
    if (ride.musicAllowed) {
      chips.add(const AmenityChip(
        icon: Icons.music_note,
        label: AppStrings.music,
      ));
    }
    if (ride.isRecurring) {
      chips.add(const AmenityChip(
        icon: Icons.repeat,
        label: AppStrings.recurring,
      ));
    }
    return chips;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final List<Widget> amenities = _amenities(colors);

    return Semantics(
      label: _semanticLabel,
      button: true,
      child: Card(
        child: InkWell(
          // --- the three gestures required by the PRD -------------------
          onTap: onTap, // open the detail screen
          onLongPress: onLongPress, // toggle bookmark + SnackBar
          onDoubleTap: onDoubleTap, // quick-save + heart animation
          borderRadius: BorderRadius.circular(AppTheme.radius),
          child: Stack(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    // 1. Route + saved indicator + price badge.
                    Row(
                      children: <Widget>[
                        Icon(Icons.route, size: 18, color: colors.primary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            ride.routeLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (isSaved) ...<Widget>[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.favorite,
                            size: 16,
                            color: colors.error,
                            semanticLabel: AppStrings.savedMsg,
                          ),
                        ],
                        const SizedBox(width: 8),
                        PriceBadge(price: ride.pricePerSeat),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // 2. Date, time and remaining seats.
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.schedule,
                          size: 16,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${Formatters.relativeDate(ride.departureTime)} · '
                            '${Formatters.time(ride.departureTime)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ),
                        Icon(
                          ride.hasSeats ? Icons.event_seat : Icons.event_busy,
                          size: 16,
                          color: ride.hasSeats
                              ? colors.onSurfaceVariant
                              : colors.error,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          ride.hasSeats
                              ? Formatters.seats(ride.seatsAvailable)
                              : AppStrings.rideFull,
                          style: text.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: ride.hasSeats
                                ? colors.onSurfaceVariant
                                : colors.error,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Divider(),
                    const SizedBox(height: 10),
                    // 3. Driver line.
                    Row(
                      children: <Widget>[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(
                            ride.driver.avatarAsset,
                            width: 28,
                            height: 28,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Icon(
                              Icons.person,
                              size: 28,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            ride.driver.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        RatingStars(rating: ride.driver.rating, size: 14),
                      ],
                    ),
                    // 4. Amenity chips (only when there is at least one).
                    if (amenities.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 10),
                      // Wrap instead of Row: chips flow to the next line on
                      // 360dp-wide phones instead of overflowing.
                      Wrap(spacing: 6, runSpacing: 6, children: amenities),
                    ],
                  ],
                ),
              ),
              // Quick-save feedback: a heart that pops in the middle of the
              // card and fades away (driven by showHeartOverlay).
              Center(
                child: IgnorePointer(
                  child: AnimatedScale(
                    scale: showHeartOverlay ? 1 : 0,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutBack,
                    child: AnimatedOpacity(
                      opacity: showHeartOverlay ? 1 : 0,
                      duration: const Duration(milliseconds: 250),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colors.error,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.favorite,
                          size: 44,
                          color: colors.onError,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
