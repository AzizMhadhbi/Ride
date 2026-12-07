import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/spacing.dart';
import 'section_header.dart';

/// Grouped content inside a white, hairline-bordered card.
///
/// Stateless: it owns only the surface, the rounded corners and the heading.
/// Every child and every value comes from the screen, which keeps the state —
/// this widget never decides what a section contains.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    required this.children,
    this.trailing,
  });

  /// Heading of the group, always from `AppStrings`.
  final String title;

  /// Content rows of the group.
  final List<Widget> children;

  /// Optional widget pinned to the right of the heading.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    // Material (not a decorated Container) so ListTiles keep their ink splash
    // and background: Flutter asserts if a coloured DecoratedBox sits between
    // a ListTile and its Material ancestor.
    return Material(
      color: colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SectionHeader(
              title: title,
              trailing: trailing,
              padding: EdgeInsets.zero,
            ),
            const SizedBox(height: AppSpacing.md),
            ...children,
          ],
        ),
      ),
    );
  }
}
