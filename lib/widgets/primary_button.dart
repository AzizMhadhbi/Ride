import 'package:material_ui/material_ui.dart';

/// Full-width primary action button (e.g. "Publish", "Apply filters").
///
/// Stateless on purpose: it only renders a label and forwards [onPressed] to
/// its parent, which owns the real behaviour (validation, navigation, ...).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  /// Text shown on the button (always taken from `AppStrings`).
  final String label;

  /// `null` disables the button — Material draws it greyed out automatically.
  final VoidCallback? onPressed;

  /// Optional leading icon.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    // A local variable (not the field) so Dart can promote it to non-null.
    final IconData? leadingIcon = icon;

    final Widget button = leadingIcon == null
        ? ElevatedButton(
            onPressed: onPressed,
            child: Text(label),
          )
        : ElevatedButton.icon(
            onPressed: onPressed,
            icon: Icon(leadingIcon),
            label: Text(label),
          );

    return SizedBox(width: double.infinity, child: button);
  }
}
