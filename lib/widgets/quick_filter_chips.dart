import 'package:material_ui/material_ui.dart';

import '../utils/app_strings.dart';

/// Horizontal row of quick FilterChips plus the "Clear filters" action chip.
///
/// Stateless: every value and every callback comes from the parent (the
/// HomeScreen), which owns the actual state — this widget only renders it.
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: <Widget>[
          _chip(
            label: AppStrings.chipToday,
            selected: todayOnly,
            icon: Icons.today,
            onSelected: onTodayChanged,
          ),
          const SizedBox(width: 8),
          _chip(
            label: AppStrings.chipWomenOnly,
            selected: womenOnly,
            icon: Icons.female,
            onSelected: onWomenOnlyChanged,
          ),
          const SizedBox(width: 8),
          _chip(
            label: AppStrings.chipCheap,
            selected: cheapOnly,
            icon: Icons.payments_outlined,
            onSelected: onCheapChanged,
          ),
          if (hasActiveFilters) ...<Widget>[
            const SizedBox(width: 8),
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

  /// One chip. The icon changes with the selection, so the state is never
  /// communicated by colour alone.
  Widget _chip({
    required String label,
    required bool selected,
    required IconData icon,
    required ValueChanged<bool> onSelected,
  }) {
    return FilterChip(
      selected: selected,
      showCheckmark: false,
      avatar: Icon(selected ? Icons.check_circle : icon, size: 18),
      label: Text(label),
      onSelected: onSelected,
    );
  }
}
