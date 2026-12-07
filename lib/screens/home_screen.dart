import 'package:material_ui/material_ui.dart';

import '../data/ride_repository.dart';
import '../models/reservation.dart';
import '../models/ride.dart';
import '../models/ride_filter.dart';
import '../utils/app_strings.dart';
import '../utils/board_query.dart';
import '../utils/navigation.dart';
import '../utils/snackbar.dart';
import '../widgets/board_header.dart';
import '../widgets/empty_state.dart';
import '../widgets/home_header.dart';
import '../widgets/ride_board.dart';

/// SCREEN 1 — "Ride Board".
///
/// StatefulWidget because it owns ALL the mutable state of the board: the
/// rides loaded from the JSON asset, the search text, the active filter, the
/// quick chips, the saved ids and the swipe-undo memory. Every change is
/// published with [setState] so the list rebuilds.
///
/// Navigation and data queries are delegated (`navigation.dart`,
/// `BoardQuery`), so this file is only about state and events.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.repository = const RideRepository()});

  /// Where the rides come from. The app always uses the bundled JSON; tests
  /// pass an in-memory subclass so they never touch the asset bundle.
  final RideRepository repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// Keeps the text field under our control (needed to clear it).
  final TextEditingController _searchController = TextEditingController();
  // --- board data ---------------------------------------------------------
  List<Ride> _rides = <Ride>[];
  bool _isLoading = true;
  bool _hasError = false;

  // --- user selections ----------------------------------------------------
  final Set<String> _savedIds = <String>{};
  final List<Reservation> _reservations = <Reservation>[];
  String _searchQuery = '';
  RideFilter _filter = const RideFilter();
  bool _todayOnly = false; // quick chip
  bool _cheapOnly = false; // quick chip ("Under 10 TND")

  // --- transient UI state -------------------------------------------------
  String? _flashRideId; // ride currently showing the quick-save heart
  Ride? _removedRide; // last swipe-hidden ride, kept for UNDO
  int _removedIndex = 0;
  @override
  void initState() {
    super.initState();
    _loadRides();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ============================================================ data =======

  /// Loads the seed rides once at startup.
  ///
  /// The future is handled here (not inside `build`) so rebuilding the widget
  /// never restarts the asset loading.
  Future<void> _loadRides() async {
    setState(() { _isLoading = true; _hasError = false; });
    try {
      final List<Ride> loaded = await widget.repository.loadRides();
      if (!mounted) return;
      setState(() { _rides = loaded; _isLoading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() { _hasError = true; _isLoading = false; });
    }
  }

  // ========================================================== helpers ======

  /// Board content after the filter screen, the live search and the chips.
  ///
  /// The rules live in [BoardQuery] (PRD: no business logic in `build()`).
  BoardQuery get _query => BoardQuery(
        filter: _filter,
        searchQuery: _searchQuery,
        todayOnly: _todayOnly,
        cheapOnly: _cheapOnly,
      );

  List<Ride> _visibleRides() => _query.apply(_rides);

  /// `true` when at least one filter/chip/search is narrowing the board.
  bool get _hasActiveFilters => _query.isNarrowing;

  /// Saved rides in board order, ready for the saved-rides screen.
  List<Ride> _savedRides() =>
      _rides.where((Ride ride) => _savedIds.contains(ride.id)).toList();

  /// Total active seats currently reserved by the student.
  int get _activeReservedSeatsCount => _reservations
      .where((Reservation r) => r.isActive)
      .fold<int>(0, (int sum, Reservation r) => sum + r.seatsReserved);

  /// Records a new reservation entry when a ride's seat count drops.
  void _recordReservationIfBooked(Ride before, Ride after) {
    final int booked = before.seatsAvailable - after.seatsAvailable;
    if (booked <= 0) return;
    _reservations.insert(
      0,
      Reservation(
        id: 'res_${DateTime.now().microsecondsSinceEpoch}_${_reservations.length}',
        ride: after,
        reservedAt: DateTime.now(),
        seatsReserved: booked,
      ),
    );
  }

  // ======================================================= event handlers ==

  /// onTap -> open the detail screen with the FULL ride object.
  ///
  /// The detail screen may return a modified ride (seat reserved), so we wait
  /// for the result and update our list with it.
  Future<void> _openRide(Ride ride) async {
    final Ride? updated = await pushRideDetail(context, ride);
    if (updated == null || !mounted) return;

    setState(() {
      final int index = _rides.indexWhere((Ride r) => r.id == updated.id);
      if (index != -1) _rides[index] = updated;
      _recordReservationIfBooked(ride, updated);
    });
    if (updated.seatsAvailable < ride.seatsAvailable) {
      showSnack(context, AppStrings.reservedMsg);
    }
  }

  /// onLongPress -> toggle the bookmark and confirm with a SnackBar.
  void _toggleSaved(Ride ride) {
    final bool willSave = !_savedIds.contains(ride.id);
    // setState with an expression: add OR remove, never both.
    setState(() => willSave
        ? _savedIds.add(ride.id)
        : _savedIds.remove(ride.id));
    showSnack(context, willSave ? AppStrings.savedMsg : AppStrings.unsaveMsg);
  }

  /// onDoubleTap -> quick-save (only ever ADDS) with the animated heart.
  void _quickSave(Ride ride) {
    final bool isNew = !_savedIds.contains(ride.id);
    setState(() {
      if (isNew) _savedIds.add(ride.id);
      _flashRideId = ride.id; // RideCard animates the heart while this is set
    });
    if (isNew) showSnack(context, AppStrings.savedMsg);

    // Remove the overlay after the animation finished (700 ms).
    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() {
        if (_flashRideId == ride.id) _flashRideId = null;
      });
    });
  }

  /// Swipe (endToStart) -> hide the ride, then offer UNDO in a SnackBar.
  void _hideRide(Ride ride) {
    final int index = _rides.indexWhere((Ride r) => r.id == ride.id);
    if (index == -1) return;

    setState(() {
      _removedRide = ride;
      _removedIndex = index;
      _rides.removeAt(index); // removes the Dismissible from the list too
    });
    showSnack(
      context,
      AppStrings.hiddenMsg,
      actionLabel: AppStrings.undo,
      onAction: _restoreRide,
    );
  }

  /// Puts the swipe-hidden ride back where it was (SnackBar UNDO action).
  void _restoreRide() {
    final Ride? ride = _removedRide;
    if (ride == null) return;
    final int index = _removedIndex.clamp(0, _rides.length).toInt();
    setState(() { _rides.insert(index, ride); _removedRide = null; });
  }

  /// FAB -> open the form and add the returned ride at the top of the list.
  Future<void> _openPostRide() async {
    final Ride? newRide = await pushPostRide(context);
    if (newRide == null || !mounted) return;

    // Added at index 0 of the SOURCE list; the active sort then places it on
    // the board (default "earliest" order).
    setState(() => _rides.insert(0, newRide));
    showSnack(context, AppStrings.postedMsg);
  }

  /// Header filter icon -> edit the filter and receive the new one back.
  Future<void> _openFilters() async {
    final RideFilter? result = await pushFilters(context, _filter);
    if (result == null || !mounted) return;
    setState(() => _filter = result);
  }

  /// Header bookmark icon -> review the saved rides.
  ///
  /// The screen returns the list as it stands when it closes, so removals
  /// done there (and any seat reserved there) are applied here in one go.
  Future<void> _openSaved() async {
    final List<Ride>? result = await pushSavedRides(context, _savedRides());
    if (result == null || !mounted) return;

    setState(() {
      _savedIds
        ..clear()
        ..addAll(result.map((Ride ride) => ride.id));
      for (final Ride ride in result) {
        final int index = _rides.indexWhere((Ride r) => r.id == ride.id);
        if (index != -1) {
          _recordReservationIfBooked(_rides[index], ride);
          _rides[index] = ride;
        }
      }
    });
  }

  /// Header ticket icon -> review reserved seats and reservation history.
  ///
  /// Any reservation cancelled there releases its seat back onto the board.
  Future<void> _openReservations() async {
    final List<Reservation>? result = await pushReservations(
      context,
      List<Reservation>.of(_reservations),
    );
    if (result == null || !mounted) return;

    final Set<String> previouslyActiveIds = _reservations
        .where((Reservation r) => r.isActive)
        .map((Reservation r) => r.id)
        .toSet();

    setState(() {
      for (final Reservation updated in result) {
        if (updated.isCancelled && previouslyActiveIds.contains(updated.id)) {
          final int index =
              _rides.indexWhere((Ride r) => r.id == updated.ride.id);
          if (index != -1) {
            _rides[index] = _rides[index].copyWith(
              seatsAvailable:
                  _rides[index].seatsAvailable + updated.seatsReserved,
            );
          }
        }
      }
      _reservations
        ..clear()
        ..addAll(result);
    });
  }

  /// Empty state / "Clear filters" chip -> remove every constraint at once.
  void _clearFilters() => setState(() {
        _searchQuery = '';
        _searchController.clear();
        _filter = const RideFilter();
        _todayOnly = false;
        _cheapOnly = false;
      });

  // ======================================================= build pieces ====

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openPostRide, // opens PostRideScreen
        tooltip: AppStrings.fabLabel,
        icon: const Icon(Icons.add),
        label: const Text(AppStrings.fabLabel),
      ),
      body: Column(
        children: <Widget>[
          // Tall branded header; it includes the top SafeArea so its white
          // surface also covers the status bar on notched phones.
          HomeHeader(
            onOpenSaved: _openSaved,
            onOpenReservations: _openReservations,
            onOpenFilters: _openFilters,
            reservedSeatsCount: _activeReservedSeatsCount,
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: _buildBody(),
            ),
          ),
        ],
      ),
    );
  }

  /// Chooses between loading / error / the real board.
  Widget _buildBody() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_hasError) {
      return EmptyState(
        icon: Icons.cloud_off,
        title: AppStrings.loadError,
        subtitle: AppStrings.loadErrorHint,
        actionLabel: AppStrings.retry,
        onAction: _loadRides,
      );
    }
    return Column(
      children: <Widget>[
        BoardHeader(
          searchController: _searchController,
          todayOnly: _todayOnly,
          womenOnly: _filter.womenOnlyOnly,
          cheapOnly: _cheapOnly,
          hasActiveFilters: _hasActiveFilters,
          // Each callback just writes one value and rebuilds the board.
          onSearchChanged: (String value) =>
              setState(() => _searchQuery = value),
          onTodayChanged: (bool value) => setState(() => _todayOnly = value),
          // The women-only chip edits the filter itself (uses copyWith).
          onWomenOnlyChanged: (bool value) =>
              setState(() => _filter = _filter.copyWith(womenOnlyOnly: value)),
          onCheapChanged: (bool value) => setState(() => _cheapOnly = value),
          onClear: _clearFilters,
        ),
        Expanded(
          child: RideBoard(
            rides: _visibleRides(),
            savedIds: _savedIds,
            flashRideId: _flashRideId,
            onTap: _openRide,
            onLongPress: _toggleSaved,
            onDoubleTap: _quickSave,
            onDismissed: _hideRide,
            onClearFilters: _clearFilters,
          ),
        ),
      ],
    );
  }
}
