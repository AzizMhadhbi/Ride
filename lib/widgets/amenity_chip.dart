import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/spacing.dart';

/// Small icon + label pill for a ride option (luggage, women only, music...).
///
/// Stateless and data-driven: the caller decides icon, label, accent colour
/// and whether the option is active, so the same widget works on the detail
/// screen and in the post-a-ride summary. The accent is only used as a soft
/// tint and an icon colour — the label itself always stays readable text.
class AmenityChip extends StatelessWidget {
  const AmenityChip({
    super.key,
    required this.icon,
    required this.label,
    this.highlighted = false,
    this.color,
  });

  /// Material icon illustrating the option.
  final IconData icon;

  /// Human readable option name (from `AppStrings`).
  final String label;

  /// `true` when the option is active for this ride (tinted, stronger icon).
  final bool highlighted;

  /// Accent for the icon and the tint; defaults to the primary blue.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextStyle? style = Theme.of(context).textTheme.labelMedium?.copyWith(
          color: colors.onSurface,
          fontWeight: FontWeight.w600,
        );

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: highlighted
            ? (color ?? colors.primary).withValues(alpha: 0.08)
            : colors.surface,
        border: Border.all(
          color: highlighted
              ? (color ?? colors.primary).withValues(alpha: 0.35)
              : colors.outlineVariant,
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusChip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min, // the pill only takes what it needs
        children: <Widget>[
          Icon(
            icon,
            size: 16,
            color: highlighted
                ? (color ?? colors.primary)
                : colors.onSurfaceVariant,
          ),
          const SizedBox(width: AppSpacing.xs),
          // Flexible + two lines: at a large system text scale a single line
          // does not fit a 360 dp screen, and letting the pill grow instead of
          // overflowing keeps the full label readable.
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}
