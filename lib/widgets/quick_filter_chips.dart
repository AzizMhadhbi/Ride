import 'package:material_ui/material_ui.dart';

import '../utils/app_strings.dart';
import '../utils/spacing.dart';

/// Horizontal row of quick [FilterChip]s plus the "Clear filters" action chip.
///
/// Stateless: every value and every callback comes from the parent (the
/// HomeScreen), which owns the actual state. The selected fill, the checkmark
/// and the label colour are therefore driven by real filter state, never by a
/// local visual toggle.
class QuickFilterChips extends StatelessWidget {
  const QuickFilterChips({
    super.key,
    required this.todayOnly,
    required this.womenOnly,
    required this.cheapOnly,
    required this.hasActiveFilters,
    required this.onTodayChanged,
    required this.onWomenOnlyChanged,
    required this.onCheapChanged,
    required this.onClear,
  });

  final bool todayOnly;
  final bool womenOnly;
  final bool cheapOnly;

  /// Shows the "Clear filters" chip only when something is active.
  final bool hasActiveFilters;

  final ValueChanged<bool> onTodayChanged;
  final ValueChanged<bool> onWomenOnlyChanged;
  final ValueChanged<bool> onCheapChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        children: <Widget>[
          _chip(
            label: AppStrings.chipToday,
            selected: todayOnly,
            icon: Icons.today,
            onSelected: onTodayChanged,
          ),
          const SizedBox(width: AppSpacing.sm),
          _chip(
            label: AppStrings.chipWomenOnly,
            selected: womenOnly,
            icon: Icons.female,
            onSelected: onWomenOnlyChanged,
          ),
          const SizedBox(width: AppSpacing.sm),
          _chip(
            label: AppStrings.chipCheap,
            selected: cheapOnly,
            icon: Icons.payments_outlined,
            onSelected: onCheapChanged,
          ),
          if (hasActiveFilters) ...<Widget>[
            const SizedBox(width: AppSpacing.sm),
            ActionChip(
              avatar: const Icon(Icons.close, size: 18),
              label: const Text(AppStrings.clearFilters),
              onPressed: onClear,
            ),
          ],
        ],
      ),
    );
  }

  /// One tappable chip. A checkmark (not colour alone) confirms selection; the
  /// icon is only shown while the chip is off, which keeps the selected state
  /// visually calm and unambiguous.
  Widget _chip({
    required String label,
    required bool selected,
    required IconData icon,
    required ValueChanged<bool> onSelected,
  }) {
    return FilterChip(
      selected: selected,
      showCheckmark: true,
      avatar: selected ? null : Icon(icon, size: 18),
      label: Text(label),
      onSelected: onSelected,
    );
  }
}
