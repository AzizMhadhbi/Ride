import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/app_strings.dart';
import '../utils/spacing.dart';
import 'amenity_chip.dart';

/// Live preview of the ride the user is composing (PRD: "summary / preview").
///
/// Stateless on purpose: the parent passes the CURRENT text of every field and
/// a listener makes it rebuild on each keystroke, so this widget only renders
/// what it is given — it never parses or stores anything itself.
class RideSummary extends StatelessWidget {
  const RideSummary({
    super.key,
    required this.origin,
    required this.destination,
    required this.departure,
    required this.seats,
    required this.price,
    required this.womenOnly,
  });

  /// Raw text of each form field (may still be empty).
  final String origin;
  final String destination;
  final String departure;
  final String seats;
  final String price;

  /// Women-only switch of the form.
  final bool womenOnly;

  /// [value] when it contains something, `AppStrings.notSet` otherwise — so a
  /// half-filled form still shows a complete, honest summary.
  String _orNotSet(String value) {
    final String trimmed = value.trim();
    return trimmed.isEmpty ? AppStrings.notSet : trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  AppStrings.summaryTitle,
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              // Preview tag: a quiet caption, not a second primary action.
              Text(
                AppStrings.preview,
                style: text.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.md),
          _line(context, Icons.trip_origin, _orNotSet(origin)),
          _line(context, Icons.location_on, _orNotSet(destination)),
          _line(context, Icons.schedule, _orNotSet(departure)),
          _line(context, Icons.event_seat, _orNotSet(seats)),
          _line(context, Icons.payments_outlined, _orNotSet(price)),
          if (womenOnly) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            const AmenityChip(
              icon: Icons.female,
              label: AppStrings.womenOnly,
              highlighted: true,
              color: AppTheme.violet,
            ),
          ],
        ],
      ),
    );
  }

  /// One "icon + value" line of the preview.
  Widget _line(BuildContext context, IconData icon, String value) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 18, color: colors.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
