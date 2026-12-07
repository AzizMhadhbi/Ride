import 'package:material_ui/material_ui.dart';

import '../utils/app_strings.dart';
import '../utils/spacing.dart';

/// Live search box with a clear button that appears as soon as there is text.
///
/// StatefulWidget because it listens to the controller to show/hide the clear
/// icon on every keystroke; the PARENT only decides what the text means (it
/// filters the board from its own `onChanged` callback).
class SearchField extends StatefulWidget {
  const SearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.hint,
  });

  /// Text controller owned by the parent screen.
  final TextEditingController controller;

  /// Called on every keystroke (and explicitly when the clear button is used).
  final ValueChanged<String> onChanged;

  /// Placeholder text; falls back to `AppStrings.searchHint`.
  final String? hint;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  @override
  void initState() {
    super.initState();
    // The controller belongs to the parent, so we only ATTACH a listener here
    // and detach it in dispose (we never dispose someone else's controller).
    widget.controller.addListener(_refresh);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_refresh);
    super.dispose();
  }

  /// Rebuilds this widget whenever the text changes.
  void _refresh() => setState(() {});

  /// Clears the field and tells the parent the query is now empty.
  void _clear() {
    widget.controller.clear();
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: TextField(
        controller: widget.controller,
        onChanged: widget.onChanged, // fires on every keystroke
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: widget.hint ?? AppStrings.searchHint,
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: widget.controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: AppStrings.clearSearch,
                  onPressed: _clear,
                  icon: const Icon(Icons.close),
                ),
        ),
      ),
    );
  }
}
