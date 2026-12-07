import 'package:material_ui/material_ui.dart';

import '../models/ride.dart';
import '../theme/app_theme.dart';
import '../utils/spacing.dart';
import 'route_ticket.dart';

/// Hero header of the detail screen: the same signature ticket as the board.
///
/// Stateless: it only draws the immutable [Ride] it receives. Reusing
/// [RouteTicket] means the route, departure time, relative date and price are
/// presented exactly as they were on the card the user tapped — no second
/// visual language, no duplicated route/date fields further down the screen.
class RideHeader extends StatelessWidget {
  const RideHeader({super.key, required this.ride});

  /// Ride whose route, time and price fill the ticket.
  final Ride ride;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      ),
      child: RouteTicket(ride: ride),
    );
  }
}
