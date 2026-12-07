import 'package:material_ui/material_ui.dart';

/// Small icon + label pill for a ride option (luggage, women only, music...).
///
/// Stateless and data-driven: the caller decides icon, label and whether the
/// option is highlighted, so the same widget works on the card and in the
/// detail screen.
class AmenityChip extends StatelessWidget {
  const AmenityChip({
    super.key,
    required this.icon,
    required this.label,
    this.highlighted = false,
  });

  /// Material icon illustrating the option.
  final IconData icon;

  /// Human readable option name (from `AppStrings`).
  final String label;

  /// `true` when the option is active for this ride (stronger border).
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: highlighted ? colors.secondaryContainer : colors.surface,
        border: Border.all(
          color: highlighted ? colors.primary : colors.outlineVariant,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min, // the pill only takes what it needs
        children: <Widget>[
          Icon(
            icon,
            size: 16,
            color: highlighted ? colors.onSecondaryContainer : colors.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          // Flexible + two lines: at 200% text scale a single line does not fit
          // a 360 dp screen, and letting the pill grow instead of overflowing
          // keeps the full label readable (a plain Row gives the Text infinite
          // width and would overflow).
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.labelSmall?.copyWith(
                color: highlighted ? colors.onSecondaryContainer : colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
