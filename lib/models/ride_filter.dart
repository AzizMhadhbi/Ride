import 'ride.dart';

/// How the ride list is ordered on the board.
enum RideSortBy {
  /// Earliest departure first (default).
  earliest,

  /// Lowest price first.
  cheapest,
}

/// Immutable description of the active search criteria.
///
/// The FilterScreen edits a **local copy** of this object and returns it with
/// `Navigator.pop(context, newFilter)`; HomeScreen then applies it to the list.
///
/// Note: `copyWith` treats `null` as "keep the current value" (the usual Dart
/// convention), so a screen that wants to CLEAR a field simply constructs a
/// new [RideFilter] instead of calling `copyWith`.
class RideFilter {
  const RideFilter({
    this.origin,
    this.destination,
    this.maxPrice,
    this.minSeats = 1,
    this.womenOnlyOnly = false,
    this.sortBy = RideSortBy.earliest,
  });

  /// Text typed in the origin field, or `null` when empty.
  final String? origin;

  /// Text typed in the destination field, or `null` when empty.
  final String? destination;

  /// Highest acceptable price per seat (TND), or `null` for "any price".
  final double? maxPrice;

  /// Minimum number of free seats (always >= 1).
  final int minSeats;

  /// When `true`, only rides flagged `womenOnly` are shown.
  final bool womenOnlyOnly;

  /// Active ordering.
  final RideSortBy sortBy;

  /// `true` when the filter would not remove or reorder anything.
  bool get isDefault =>
      (origin == null || origin!.trim().isEmpty) &&
      (destination == null || destination!.trim().isEmpty) &&
      maxPrice == null &&
      minSeats <= 1 &&
      !womenOnlyOnly &&
      sortBy == RideSortBy.earliest;

  /// Returns a copy where only the given fields are replaced.
  RideFilter copyWith({
    String? origin,
    String? destination,
    double? maxPrice,
    int? minSeats,
    bool? womenOnlyOnly,
    RideSortBy? sortBy,
  }) {
    return RideFilter(
      origin: origin ?? this.origin,
      destination: destination ?? this.destination,
      maxPrice: maxPrice ?? this.maxPrice,
      minSeats: minSeats ?? this.minSeats,
      womenOnlyOnly: womenOnlyOnly ?? this.womenOnlyOnly,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  /// Whether [ride] passes every active constraint (used by the live search).
  bool matches(Ride ride) {
    final String originQuery = origin?.trim().toLowerCase() ?? '';
    if (originQuery.isNotEmpty &&
        !ride.origin.toLowerCase().contains(originQuery)) {
      return false;
    }

    final String destinationQuery = destination?.trim().toLowerCase() ?? '';
    if (destinationQuery.isNotEmpty &&
        !ride.destination.toLowerCase().contains(destinationQuery)) {
      return false;
    }

    if (maxPrice != null && ride.pricePerSeat > maxPrice!) {
      return false;
    }
    if (ride.seatsAvailable < minSeats) {
      return false;
    }
    if (womenOnlyOnly && !ride.womenOnly) {
      return false;
    }
    return true;
  }

  /// Filters [rides] with [matches] and sorts the result with [sortBy].
  ///
  /// Kept out of `build()` on purpose: HomeScreen calls this from a helper so
  /// the widget tree only deals with rendering.
  List<Ride> applyTo(List<Ride> rides) {
    final List<Ride> result = rides.where(matches).toList(growable: true);
    result.sort((Ride a, Ride b) => sortBy == RideSortBy.cheapest
        ? a.pricePerSeat.compareTo(b.pricePerSeat)
        : a.departureTime.compareTo(b.departureTime));
    return result;
  }
}
