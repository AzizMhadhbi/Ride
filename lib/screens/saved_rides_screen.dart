import 'package:material_ui/material_ui.dart';

import '../models/ride.dart';
import '../utils/app_strings.dart';
import '../utils/navigation.dart';
import '../utils/snackbar.dart';
import '../widgets/compact_ride_card.dart';
import '../widgets/empty_state.dart';

/// SCREEN 5 — the rides bookmarked with a long-press on the board (PRD §4.5).
///
/// StatefulWidget because it works on a LOCAL copy of the list: removals and
/// seat reservations happen here first, and the up-to-date list is handed
/// back to HomeScreen with `Navigator.pop(context, rides)` — including when
/// the user leaves through the AppBar / system back button (see [PopScope]).
class SavedRidesScreen extends StatefulWidget {
  const SavedRidesScreen({super.key, required this.saved});

  /// Saved rides as they are on the board right now.
  final List<Ride> saved;

  @override
  State<SavedRidesScreen> createState() => _SavedRidesScreenState();
}

class _SavedRidesScreenState extends State<SavedRidesScreen> {
  /// Working copy — never mutated behind the parent's back.
  late final List<Ride> _rides;

  @override
  void initState() {
    super.initState();
    _rides = List<Ride>.of(widget.saved);
  }

  /// Hands the CURRENT list back (HomeScreen rebuilds its saved ids from it).
  void _pop() => Navigator.pop(context, List<Ride>.of(_rides));

  /// onTap -> detail screen with the FULL ride; a reserved seat comes back
  /// here so the saved list never shows a stale seat count.
  Future<void> _openRide(Ride ride) async {
    final Ride? updated = await pushRideDetail(context, ride);
    if (updated == null || !mounted) return;
    setState(() {
      final int index = _rides.indexWhere((Ride r) => r.id == updated.id);
      if (index != -1) _rides[index] = updated;
    });
  }

  /// onLongPress -> remove the card and offer UNDO in a SnackBar.
  void _removeRide(Ride ride) {
    final int index = _rides.indexWhere((Ride r) => r.id == ride.id);
    if (index == -1) return; // already gone (double long-press)

    setState(() => _rides.removeAt(index));
    showSnack(
      context,
      AppStrings.removedFromSaved,
      actionLabel: AppStrings.undo,
      onAction: () => _restore(index, ride),
    );
  }

  /// Puts an UNDO-ed card back where it was.
  void _restore(int index, Ride ride) {
    if (!mounted) return;
    setState(() => _rides.insert(index.clamp(0, _rides.length).toInt(), ride));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // The back button must return the list too, otherwise every removal
      // done before leaving would be silently lost: veto the pop, then pop
      // ourselves WITH the result.
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) _pop();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text(AppStrings.savedRides)),
        body: SafeArea(child: _rides.isEmpty ? const _Empty() : _grid()),
      ),
    );
  }

  /// 2 columns on phones, 3 from 600 dp up (layout adapts, never overflows).
  Widget _grid() {
    return Column(
      children: <Widget>[
        // Discoverability: long-press is not visible, so it is spelled out.
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(
            AppStrings.savedHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        Expanded(child: _gridCells()),
      ],
    );
  }

  Widget _gridCells() {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int columns = constraints.maxWidth >= 600 ? 3 : 2;
        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            // Tall enough for the card content, short enough to stay compact.
            childAspectRatio: columns == 2 ? 1.35 : 1.6,
          ),
          itemCount: _rides.length,
          itemBuilder: (BuildContext context, int index) {
            final Ride ride = _rides[index];
            return CompactRideCard(
              ride: ride,
              isSaved: true,
              // onTap -> open the detail screen with the full object.
              onTap: () => _openRide(ride),
              // onLongPress -> remove from the saved list (+ UNDO).
              onLongPress: () => _removeRide(ride),
            );
          },
        );
      },
    );
  }
}

/// Empty state shown when nothing is bookmarked (stateless: it only draws).
class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      title: AppStrings.noSavedTitle,
      subtitle: AppStrings.noSavedSubtitle,
    );
  }
}
