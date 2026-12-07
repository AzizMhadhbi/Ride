import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/app_strings.dart';
import '../utils/formatters.dart';

/// Remaining-seat indicator used on every ride ticket.
///
/// Stateless: it derives its three states only from [seats]. The "last seat"
/// state is a saffron pill with BOTH a warning icon and the words "Last seat",
/// so the urgency is never conveyed by colour alone. "Full" is muted and uses
/// the busy-seat icon.
class SeatsIndicator extends StatelessWidget {
  const SeatsIndicator({super.key, required this.seats, this.compact = false});

  /// Seats still available (`0` means the ride is full).
  final int seats;

  /// Smaller padding/type for the compact saved-ride cards.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final TextStyle? style = (compact ? text.labelSmall : text.labelMedium)
        ?.copyWith(fontWeight: FontWeight.w600);

    if (seats <= 0) {
      return Semantics(
        label: AppStrings.seatsFull,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.event_busy,
              size: compact ? 14 : 16,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Text(
              AppStrings.seatsFull,
              maxLines: 1,
              style: style?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      );
    }

    if (seats == 1) {
      return Semantics(
        label: '${AppStrings.lastSeat}, ${Formatters.seats(seats)}',
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 6 : 8,
            vertical: compact ? 2 : 3,
          ),
          decoration: const ShapeDecoration(
            color: AppTheme.saffron,
            shape: StadiumBorder(),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.warning_amber_rounded,
                size: compact ? 14 : 16,
                color: AppTheme.textPrimary,
              ),
              const SizedBox(width: 4),
              Text(
                AppStrings.lastSeat,
                maxLines: 1,
                style: style?.copyWith(
                  color: AppTheme.textPrimary,
                  fontFeatures: AppTheme.tabularFigures,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Semantics(
      label: Formatters.seats(seats),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.event_seat,
            size: compact ? 14 : 16,
            color: colors.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(
            Formatters.seats(seats),
            maxLines: 1,
            style: style?.copyWith(
              color: colors.onSurfaceVariant,
              fontFeatures: AppTheme.tabularFigures,
            ),
          ),
        ],
      ),
    );
  }
}
