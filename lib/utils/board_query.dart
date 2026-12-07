import '../models/ride.dart';
import '../models/ride_filter.dart';

/// The three criteria of the "Ride Board", applied on top of each other:
/// the FilterScreen result, the live search text and the two quick chips.
///
/// Pure data logic, extracted from HomeScreen on purpose (PRD rule: no
/// business logic inside `build()`). The screen builds one of these, asks for
/// the visible list and only has to render it.
class BoardQuery {
  const BoardQuery({
    required this.filter,
    required this.searchQuery,
    required this.todayOnly,
    required this.cheapOnly,
  });

  /// Result of the filter screen (origin, destination, price, seats, sort).
  final RideFilter filter;

  /// Raw text typed in the search field (matched on both cities).
  final String searchQuery;

  /// "Today" quick chip.
  final bool todayOnly;

  /// "Under 10 TND" quick chip.
  final bool cheapOnly;

  /// `true` when at least one criterion narrows the board — this drives the
  /// "Clear filters" chip and decides between the board and the empty state.
  bool get isNarrowing =>
      searchQuery.trim().isNotEmpty ||
      !filter.isDefault ||
      todayOnly ||
      cheapOnly;

  /// Filters with [RideFilter] first, then the search text, then the chips.
  ///
  /// Order matters: `applyTo` also SORTS, so the search/chips only ever
  /// remove rows and never disturb the active ordering.
  List<Ride> apply(List<Ride> rides) {
    List<Ride> result = filter.applyTo(rides);

    final String query = searchQuery.trim().toLowerCase();
    result = result.where((Ride ride) {
      // Live text search on both cities.
      if (query.isNotEmpty &&
          !ride.origin.toLowerCase().contains(query) &&
          !ride.destination.toLowerCase().contains(query)) {
        return false;
      }
      if (todayOnly && !isToday(ride.departureTime)) return false;
      if (cheapOnly && ride.pricePerSeat >= 10) return false;
      return true;
    }).toList(growable: true);

    return result;
  }

  /// `true` when [value] falls on the current local calendar day.
  static bool isToday(DateTime value) {
    final DateTime now = DateTime.now();
    return value.year == now.year &&
        value.month == now.month &&
        value.day == now.day;
  }
}
