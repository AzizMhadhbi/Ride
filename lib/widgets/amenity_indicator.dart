import 'package:material_ui/material_ui.dart';

/// Quiet, non-interactive amenity indicator: one icon on a faint round tint.
///
/// Stateless and decorative in shape, but NOT in meaning: it carries a
/// [Semantics] label and a [Tooltip] so "women only" and "luggage allowed" are
/// never guessed from a shape or a colour. It deliberately has no outline and
/// no pill, which makes it visually distinct from the tappable filter chips.
class AmenityIndicator extends StatelessWidget {
  const AmenityIndicator({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
  });

  /// Material icon representing the amenity.
  final IconData icon;

  /// Human-readable name, also used as the tooltip and screen-reader label.
  final String label;

  /// Accent colour (violet for women-only, blue for luggage).
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Semantics(
        label: label,
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 16, color: color),
        ),
      ),
    );
  }
}
