import 'package:material_ui/material_ui.dart';

import '../models/ride.dart';
import '../utils/app_strings.dart';
import '../utils/formatters.dart';
import '../utils/spacing.dart';
import 'section_card.dart';

/// The "Ride info" card of the detail screen: seats, car and notes.
///
/// Stateless: it only renders the immutable [Ride] it receives. Each row
/// stacks its label above its value, so long car models and notes stay
/// readable at 1.3x text scale without a fixed-width label column.
class RideInfoCard extends StatelessWidget {
  const RideInfoCard({super.key, required this.ride});

  /// Ride whose seat count, car and notes are listed.
  final Ride ride;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: AppStrings.rideInfo,
      children: <Widget>[
        _InfoRow(
          icon: Icons.event_seat,
          label: AppStrings.seatsLabel,
          value: ride.hasSeats
              ? Formatters.seats(ride.seatsAvailable)
              : AppStrings.rideFull,
        ),
        const SizedBox(height: AppSpacing.md),
        _InfoRow(
          icon: Icons.directions_car,
          label: AppStrings.carLabel,
          value: ride.carModel,
        ),
        const SizedBox(height: AppSpacing.md),
        _InfoRow(
          icon: Icons.notes,
          label: AppStrings.notesLabel,
          value: ride.notes.trim().isEmpty ? AppStrings.noNotes : ride.notes,
        ),
      ],
    );
  }
}

/// One "icon | label above value" row.
class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 20, color: colors.primary),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: text.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(value, style: text.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
