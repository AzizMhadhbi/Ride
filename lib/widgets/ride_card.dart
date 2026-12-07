import 'package:material_ui/material_ui.dart';

import '../models/ride.dart';
import '../theme/app_theme.dart';
import '../utils/app_strings.dart';
import '../utils/formatters.dart';
import 'amenity_indicator.dart';
import 'driver_avatar.dart';
import 'rating_stars.dart';
import 'route_ticket.dart';
import 'seats_indicator.dart';

/// The main ride card shown in the HomeScreen list.
///
/// Stateless: it renders a [Ride] plus a few flags and forwards every gesture
/// (tap / long-press / double-tap) to the parent screen through callbacks, so
/// the parent keeps full control of the behaviour. Visually it is a ticket:
/// coloured edge strip, [RouteTicket] with the time as hero, then a quiet
/// driver/seat footer.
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

  /// `true` when the ride is bookmarked (filled heart in the footer).
  final bool isSaved;

  /// `true` while the quick-save heart animation is playing.
  final bool showHeartOverlay;

  /// Opens the detail screen.
  final VoidCallback? onTap;

  /// Toggles the bookmark.
  final VoidCallback? onLongPress;

  /// Quick-save with the animated heart.
  final VoidCallback? onDoubleTap;

  /// Accessibility summary read by TalkBack / VoiceOver. The whole card is ONE
  /// element, so the individual labels are excluded below.
  String get _semanticLabel {
    final String seats = ride.seatsAvailable <= 0
        ? AppStrings.seatsFull
        : ride.seatsAvailable == 1
            ? AppStrings.lastSeat
            : Formatters.seats(ride.seatsAvailable);
    final StringBuffer options = StringBuffer();
    if (ride.womenOnly) options.write(', ${AppStrings.womenOnly.toLowerCase()}');
    if (ride.allowsLuggage) {
      options.write(', ${AppStrings.luggage.toLowerCase()}');
    }
    return 'Ride from ${ride.origin} to ${ride.destination}, '
        '${Formatters.relativeDate(ride.departureTime)} at '
        '${Formatters.time(ride.departureTime)}, '
        '${Formatters.price(ride.pricePerSeat)} per seat, '
        '$seats, driver ${ride.driver.name}'
        '${ride.driver.isVerified ? ', ${AppStrings.verifiedDriver.toLowerCase()}' : ''}'
        ', rated ${Formatters.rating(ride.driver.rating)}'
        '${options.toString()}'
        '${isSaved ? ', saved' : ''}';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Semantics(
      label: _semanticLabel,
      button: true,
      excludeSemantics: true,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          // --- the three gestures required by the PRD -------------------
          onTap: onTap, // open the detail screen
          onLongPress: onLongPress, // toggle bookmark + SnackBar
          onDoubleTap: onDoubleTap, // quick-save + heart animation
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
          child: Stack(
            children: <Widget>[
              // Ticket edge: blue for a standard ride, violet for women-only.
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 4,
                child: ColoredBox(
                  color: ride.womenOnly ? AppTheme.violet : AppTheme.tunisianBlue,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    RouteTicket(ride: ride),
                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    _driverRow(context),
                    if (ride.womenOnly || ride.allowsLuggage) ...<Widget>[
                      const SizedBox(height: 10),
                      _amenityRow(colors),
                    ],
                  ],
                ),
              ),
              // Quick-save feedback: a heart that pops in the middle of the
              // card and fades away (driven by showHeartOverlay). Excluded
              // from semantics because the SnackBar already announces it.
              ExcludeSemantics(
                child: Center(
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
                            color: colors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.favorite,
                            size: 44,
                            color: colors.onPrimary,
                          ),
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

  /// Footer: driver identity on the left, remaining seats on the right.
  ///
  /// At a large system text scale the seat pill moves to its own line: a
  /// single row cannot hold avatar + name + rating + seats on a 360 dp phone
  /// without truncating the driver name to nothing.
  Widget _driverRow(BuildContext context) {
    final bool stack = MediaQuery.textScalerOf(context).scale(1) > 1.2;

    if (stack) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              DriverAvatar(driver: ride.driver, size: 32),
              const SizedBox(width: 8),
              Expanded(child: _driverIdentity(context)),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: SeatsIndicator(seats: ride.seatsAvailable),
          ),
        ],
      );
    }

    return Row(
      children: <Widget>[
        DriverAvatar(driver: ride.driver, size: 32),
        const SizedBox(width: 8),
        Expanded(child: _driverIdentity(context)),
        const SizedBox(width: 8),
        SeatsIndicator(seats: ride.seatsAvailable),
      ],
    );
  }

  /// Driver name, verified tick, rating and optional saved heart.
  Widget _driverIdentity(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Flexible(
              child: Text(
                ride.driver.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            if (ride.driver.isVerified) ...<Widget>[
              const SizedBox(width: 3),
              Icon(
                Icons.verified,
                size: 14,
                color: colors.primary,
                semanticLabel: AppStrings.verifiedDriver,
              ),
            ],
          ],
        ),
        const SizedBox(height: 2),
        Row(
          children: <Widget>[
            RatingStars(rating: ride.driver.rating, size: 13),
            if (isSaved) ...<Widget>[
              const SizedBox(width: 8),
              Icon(
                Icons.favorite,
                size: 12,
                color: colors.primary,
                semanticLabel: AppStrings.savedMsg,
              ),
            ],
          ],
        ),
      ],
    );
  }

  /// Only the unusual options are surfaced on the list card.
  Widget _amenityRow(ColorScheme colors) {
    return Row(
      children: <Widget>[
        if (ride.womenOnly)
          const AmenityIndicator(
            icon: Icons.female,
            label: AppStrings.womenOnly,
            color: AppTheme.violet,
          ),
        if (ride.womenOnly && ride.allowsLuggage) const SizedBox(width: 8),
        if (ride.allowsLuggage)
          AmenityIndicator(
            icon: Icons.luggage,
            label: AppStrings.luggage,
            color: colors.primary,
          ),
      ],
    );
  }
}
