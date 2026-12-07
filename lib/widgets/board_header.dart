import 'package:material_ui/material_ui.dart';

import 'quick_filter_chips.dart';
import 'search_field.dart';

/// Search field + quick-filter chips shown on top of the ride board.
///
/// Stateless on purpose: every value and every callback comes from the parent
/// screen, which owns the real state — this widget only renders it and
/// reports the events back. Keeping it apart from the board keeps both files
/// small and each one focused on a single job.
class BoardHeader extends StatelessWidget {
  const BoardHeader({
    super.key,
    required this.searchController,
    required this.todayOnly,
    required this.womenOnly,
    required this.cheapOnly,
    required this.hasActiveFilters,
    required this.onSearchChanged,
    required this.onTodayChanged,
    required this.onWomenOnlyChanged,
    required this.onCheapChanged,
    required this.onClear,
  });

  /// Text controller owned by the screen (so it can be cleared).
  final TextEditingController searchController;

  /// State of the three quick chips.
  final bool todayOnly;
  final bool womenOnly;
  final bool cheapOnly;

  /// Shows the "Clear filters" chip only when something is active.
  final bool hasActiveFilters;

  /// onChanged of the search field (fires on every keystroke).
  final ValueChanged<String> onSearchChanged;

  /// onSelected of the three chips.
  final ValueChanged<bool> onTodayChanged;
  final ValueChanged<bool> onWomenOnlyChanged;
  final ValueChanged<bool> onCheapChanged;

  /// Clears search, filter and chips at once.
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        SearchField(
          controller: searchController,
          // Live filtering: the parent re-runs the query on every keystroke.
          onChanged: onSearchChanged,
        ),
        QuickFilterChips(
          todayOnly: todayOnly,
          womenOnly: womenOnly,
          cheapOnly: cheapOnly,
          hasActiveFilters: hasActiveFilters,
          onTodayChanged: onTodayChanged,
          onWomenOnlyChanged: onWomenOnlyChanged,
          onCheapChanged: onCheapChanged,
          onClear: onClear,
        ),
      ],
    );
  }
}
