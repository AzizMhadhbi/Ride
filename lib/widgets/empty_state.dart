import 'package:material_ui/material_ui.dart';

import 'primary_button.dart';

/// Illustration + title + subtitle + optional action button.
///
/// Stateless: the parent decides WHAT to show and WHAT the button does, this
/// widget only knows how to present an empty list nicely.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
    this.imageAsset = 'assets/images/empty_state.png',
    this.icon,
  });

  /// Headline, e.g. "No rides match your search".
  final String title;

  /// Supporting sentence.
  final String subtitle;

  /// Label of the optional button, e.g. "Clear filters".
  final String? actionLabel;

  /// Handler of the optional button (null = no button).
  final VoidCallback? onAction;

  /// Path of the illustration inside `assets/images/`.
  final String imageAsset;

  /// When set, replaces the illustration (used for the error state).
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    // Local copy: Dart can promote a local variable to non-null below.
    final IconData? badgeIcon = icon;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          // Keeps the text block readable on tablets / landscape.
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (badgeIcon == null)
                // Purely decorative: the title/subtitle carry the meaning, so
                // screen readers must not announce a file name.
                Semantics(
                  excludeSemantics: true,
                  child: Image.asset(
                    imageAsset,
                    width: 220,
                    height: 176,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.directions_car, size: 96),
                  ),
                )
              else
                Icon(badgeIcon, size: 96, color: colors.primary),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
              if (actionLabel != null) ...<Widget>[
                const SizedBox(height: 24),
                PrimaryButton(label: actionLabel!, onPressed: onAction),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
