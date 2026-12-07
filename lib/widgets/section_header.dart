import 'package:material_ui/material_ui.dart';

/// Section title used above blocks of information ("Driver", "Options"...).
///
/// Stateless: it only lays out a title and an optional trailing widget.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.trailing});

  /// Section title (from `AppStrings`).
  final String title;

  /// Optional widget pinned to the right (a badge, a price, ...).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          // Null-aware element: renders nothing when there is no trailing.
          ?trailing,
        ],
      ),
    );
  }
}
