import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/app_strings.dart';
import '../utils/spacing.dart';

/// Tall home header: icon mark, app name, one-line promise and the two actions.
///
/// Stateless on purpose: it owns no state. The parent screen decides what the
/// bookmark and filter buttons do, so the header stays a pure presentation
/// widget with 48 x 48 tap targets and tooltips on both icon buttons.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.onOpenSaved,
    required this.onOpenReservations,
    required this.onOpenFilters,
    this.reservedSeatsCount = 0,
  });

  /// Opens the saved-rides screen.
  final VoidCallback onOpenSaved;

  /// Opens the student's reserved seats & reservation history screen.
  final VoidCallback onOpenReservations;

  /// Opens the filter screen.
  final VoidCallback onOpenFilters;

  /// Number of currently active reserved seats shown as a subtle badge.
  final int reservedSeatsCount;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm + 2,
            AppSpacing.sm,
            AppSpacing.sm + 2,
          ),
          child: Row(
            children: <Widget>[
              // Decorative mark: the app name next to it carries the meaning.
              ExcludeSemantics(
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(AppTheme.radiusButton),
                  ),
                  child: Icon(
                    Icons.directions_car_filled_rounded,
                    size: 24,
                    color: colors.onPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        AppStrings.appName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        AppStrings.headerSubtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                onPressed: onOpenSaved, // opens SavedRidesScreen
                tooltip: AppStrings.openSaved,
                iconSize: 24,
                style: IconButton.styleFrom(
                  minimumSize: const Size(
                    AppTheme.minTapTarget,
                    AppTheme.minTapTarget,
                  ),
                ),
                icon: const Icon(Icons.bookmark_border),
              ),
              IconButton(
                onPressed: onOpenReservations, // opens ReservationsScreen
                tooltip: AppStrings.openReservations,
                iconSize: 24,
                style: IconButton.styleFrom(
                  minimumSize: const Size(
                    AppTheme.minTapTarget,
                    AppTheme.minTapTarget,
                  ),
                ),
                icon: Badge(
                  label: Text('$reservedSeatsCount'),
                  isLabelVisible: reservedSeatsCount > 0,
                  backgroundColor: colors.primary,
                  textColor: colors.onPrimary,
                  child: const Icon(Icons.confirmation_number_outlined),
                ),
              ),
              IconButton(
                onPressed: onOpenFilters, // opens FilterScreen
                tooltip: AppStrings.openFilters,
                iconSize: 24,
                style: IconButton.styleFrom(
                  minimumSize: const Size(
                    AppTheme.minTapTarget,
                    AppTheme.minTapTarget,
                  ),
                ),
                icon: const Icon(Icons.tune),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
