import 'package:material_ui/material_ui.dart';

import '../utils/app_strings.dart';

/// Options section of the "Post a ride" form: the ride-type radio group and
/// the women-only checkbox.
///
/// Stateless on purpose: it receives the two flags and two callbacks, so the
/// screen keeps the actual state (it only ever calls `setState` there).
class RideOptions extends StatelessWidget {
  const RideOptions({
    super.key,
    required this.isRecurring,
    required this.womenOnly,
    required this.onRecurringChanged,
    required this.onWomenOnlyChanged,
  });

  /// `true` = recurring ride (second radio).
  final bool isRecurring;

  /// `true` = women-only ride (checkbox).
  final bool womenOnly;

  /// Called with the newly selected ride type.
  final ValueChanged<bool> onRecurringChanged;

  /// Called with the new checkbox value.
  final ValueChanged<bool> onWomenOnlyChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          AppStrings.labelRideType,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        // RadioGroup is the non-deprecated way of grouping radios (the
        // `groupValue:` / `onChanged:` parameters of Radio are deprecated).
        RadioGroup<bool>(
          groupValue: isRecurring,
          // onChanged fires as soon as either radio is selected.
          onChanged: (bool? value) => onRecurringChanged(value ?? false),
          child: Column(
            children: <Widget>[
              RadioListTile<bool>(
                value: false,
                title: const Text(AppStrings.oneTime),
                contentPadding: EdgeInsets.zero,
              ),
              RadioListTile<bool>(
                value: true,
                title: const Text(AppStrings.recurringRide),
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
        ),
        CheckboxListTile(
          value: womenOnly,
          // The subtitle spells the rule out: never colour-only feedback.
          title: const Text(AppStrings.womenOnly),
          subtitle: const Text(AppStrings.womenOnlyHint),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          // Checkbox flips the flag; the live summary rebuilds with it.
          onChanged: (bool? value) => onWomenOnlyChanged(value ?? false),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
