import 'package:material_ui/material_ui.dart';

/// Field building blocks shared by the "Post a ride" form.
///
/// Three small, documented, stateless widgets: they render what they are
/// given and forward every callback to the screen that owns the state.

/// Two fields side by side on wide screens, stacked on phones.
///
/// Stateless: the LayoutBuilder only decides the arrangement, never any
/// value. The 520 dp breakpoint keeps 360 dp devices free of any horizontal
/// overflow while using the extra width on tablets and landscape.
class TwoUpRow extends StatelessWidget {
  const TwoUpRow({super.key, required this.first, required this.second});

  /// Left (or top) field.
  final Widget first;

  /// Right (or bottom) field.
  final Widget second;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth < 520) {
          return Column(
            children: <Widget>[
              first,
              const SizedBox(height: 12),
              second,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(child: first),
            const SizedBox(width: 12),
            Expanded(child: second),
          ],
        );
      },
    );
  }
}

/// One labelled, validated text field of the post-a-ride form.
///
/// Stateless: the controller, the label and the validator all come from the
/// screen; this widget only builds the decorated [TextFormField].
class RideTextField extends StatelessWidget {
  const RideTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.validator,
    this.keyboard,
    this.lines = 1,
  });

  /// Controller owned by the screen (it reads the text when publishing).
  final TextEditingController controller;

  /// Field label (always from `AppStrings`).
  final String label;

  /// Placeholder shown while the field is empty.
  final String hint;

  /// Leading icon, which also helps identify the field visually.
  final IconData icon;

  /// `null` (or an omitted validator) means the field is optional.
  final String? Function(String?)? validator;

  /// Keyboard layout (numeric, phone, ...).
  final TextInputType? keyboard;

  /// Number of visible lines (notes use 3).
  final int lines;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboard,
      maxLines: lines,
      textInputAction: lines > 1 ? null : TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
      ),
    );
  }
}

/// Read-only field that opens a Material picker instead of the keyboard.
///
/// Stateless: tapping calls [onPick], which the screen implements with the
/// helpers from `utils/pickers.dart` and writes the result into the controller.
class RidePickerField extends StatelessWidget {
  const RidePickerField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    required this.onPick,
    this.validator,
  });

  /// Controller holding the current `yyyy-MM-dd` / `HH:mm` text.
  final TextEditingController controller;

  /// Field label (always from `AppStrings`).
  final String label;

  /// Placeholder shown while no value has been chosen.
  final String hint;

  /// Leading icon (calendar / clock).
  final IconData icon;

  /// Opens the matching picker; called with NO argument on tap.
  final Future<void> Function() onPick;

  /// Validator of the stored text.
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      readOnly: true, // no keyboard: the picker is the only input path
      // The WHOLE field is one big tap target (>= 48 dp) for the picker.
      onTap: () => onPick(),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        // Trailing arrow = "this opens a picker", not a keyboard.
        suffixIcon: const Icon(Icons.arrow_drop_down),
      ),
    );
  }
}
