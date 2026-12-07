import 'package:material_ui/material_ui.dart';

import '../models/ride.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'price_badge.dart';

/// Hero-style header of the detail screen.
///
/// Stateless: it draws a [Ride] it is given. The Stack lets the price badge
/// overlap the coloured box, which is what gives the "poster" look.
class RideHeader extends StatelessWidget {
  const RideHeader({super.key, required this.ride});

  /// Ride whose route, date and price are displayed.
  final Ride ride;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final TextStyle? cityStyle = text.titleLarge
        ?.copyWith(fontWeight: FontWeight.w700, color: colors.onPrimaryContainer);

    return Stack(
      children: <Widget>[
        Container(
          width: double.infinity,
          // 96dp right padding keeps the text away from the price badge.
          padding: const EdgeInsets.fromLTRB(16, 20, 96, 20),
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(AppTheme.radius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(Icons.trip_origin, size: 18, color: colors.onPrimaryContainer),
                  const SizedBox(width: 8),
                  Expanded(child: Text(ride.origin, style: cityStyle)),
                ],
              ),
              // Vertical connector line between the two cities.
              SizedBox(
                height: 18,
                child: VerticalDivider(
                  width: 14,
                  thickness: 2,
                  indent: 4,
                  color: colors.onPrimaryContainer.withValues(alpha: 0.4),
                ),
              ),
              Row(
                children: <Widget>[
                  Icon(Icons.location_on, size: 18, color: colors.onPrimaryContainer),
                  const SizedBox(width: 8),
                  Expanded(child: Text(ride.destination, style: cityStyle)),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Icon(Icons.schedule, size: 16, color: colors.onPrimaryContainer),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${Formatters.date(ride.departureTime)} · '
                      '${Formatters.time(ride.departureTime)}',
                      style: text.bodyMedium
                          ?.copyWith(color: colors.onPrimaryContainer),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          top: 14,
          right: 14,
          child: PriceBadge(price: ride.pricePerSeat),
        ),
      ],
    );
  }
}
