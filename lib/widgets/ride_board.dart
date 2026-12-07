import 'package:material_ui/material_ui.dart';

import '../models/ride.dart';
import '../utils/app_strings.dart';
import '../utils/spacing.dart';
import 'empty_state.dart';
import 'ride_card.dart';

/// The scrollable ride list: empty state, width cap on big screens, and one
/// Dismissible row per ride (swipe to hide) wrapping a [RideCard].
///
/// Stateless on purpose: it renders the [rides] it is given and forwards the
/// four gestures to the parent screen, which owns the data. Nothing here
/// knows HOW a ride is filtered, saved or hidden — it only reports the event.
class RideBoard extends StatelessWidget {
  const RideBoard({
    super.key,
    required this.rides,
    required this.savedIds,
    required this.flashRideId,
    required this.onTap,
    required this.onLongPress,
    required this.onDoubleTap,
    required this.onDismissed,
    required this.onClearFilters,
  });

  /// Already filtered and sorted rides (see `BoardQuery`).
  final List<Ride> rides;

  /// Ids currently bookmarked (draws the filled heart).
  final Set<String> savedIds;

  /// Ride currently showing the quick-save heart overlay, if any.
  final String? flashRideId;

  /// onTap -> open the detail screen.
  final ValueChanged<Ride> onTap;

  /// onLongPress -> toggle the bookmark.
  final ValueChanged<Ride> onLongPress;

  /// onDoubleTap -> quick-save with the animated heart.
  final ValueChanged<Ride> onDoubleTap;

  /// Swipe (endToStart) -> hide the ride from the board.
  final ValueChanged<Ride> onDismissed;

  /// Empty state action -> drop every active filter at once.
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    if (rides.isEmpty) {
      return EmptyState(
        title: AppStrings.noRidesTitle,
        subtitle: AppStrings.noRidesSubtitle,
        actionLabel: AppStrings.clearFilters,
        onAction: onClearFilters,
      );
    }

    final Widget list = ListView.separated(
      // 96 = breathing room for the floating action button; 16 = screen
      // padding; the 12 dp separator keeps the ticket cards from touching.
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.fabClearance,
      ),
      itemCount: rides.length,
      separatorBuilder: (BuildContext context, int index) =>
          const SizedBox(height: AppSpacing.md),
      itemBuilder: (BuildContext context, int index) =>
          _tile(context, rides[index]),
    );

    // On tablets / landscape the board is centred and capped at 720 dp so
    // cards never become absurdly wide.
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth < 700) return list;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: list,
          ),
        );
      },
    );
  }

  /// One row = Dismissible (swipe) wrapping RideCard (tap / long / double).
  Widget _tile(BuildContext context, Ride ride) {
    return Dismissible(
      key: ValueKey<String>(ride.id),
      direction: DismissDirection.endToStart,
      background: _swipeBackground(context),
      // onDismissed fires ONCE the swipe finished; the parent removes it.
      onDismissed: (DismissDirection direction) => onDismissed(ride),
      child: RideCard(
        ride: ride,
        isSaved: savedIds.contains(ride.id),
        showHeartOverlay: flashRideId == ride.id,
        onTap: () => onTap(ride),
        onLongPress: () => onLongPress(ride),
        onDoubleTap: () => onDoubleTap(ride),
      ),
    );
  }

  /// Red panel revealed while swiping (icon + text, never colour alone).
  Widget _swipeBackground(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      color: colors.errorContainer,
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            AppStrings.hideRide,
            style: TextStyle(
              color: colors.onErrorContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.delete_outline, color: colors.onErrorContainer),
        ],
      ),
    );
  }
}
