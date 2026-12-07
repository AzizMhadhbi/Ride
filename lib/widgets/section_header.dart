import 'package:material_ui/material_ui.dart';

/// Section title used above blocks of information ("Driver", "Options"...).
///
/// Stateless: it only lays out a title and an optional trailing widget. The
/// caller can trim the default spacing when the header sits inside a card.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.padding = const EdgeInsets.only(top: 16, bottom: 8),
  });

  /// Section title (from `AppStrings`).
  final String title;

  /// Optional widget pinned to the right (a badge, a price, ...).
  final Widget? trailing;

  /// Outer spacing; `EdgeInsets.zero` inside a card that pads itself.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: <Widget>[
          Expanded(
            // Screen readers jump between sections through this header flag.
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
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
