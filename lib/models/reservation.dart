import 'ride.dart';

/// Lifecycle state of a student's seat reservation.
enum ReservationStatus {
  /// Seat is currently held by the student.
  active,

  /// Student cancelled the reservation; kept for history.
  cancelled,
}

/// Immutable record of one seat reservation made by the student.
///
/// Mirrors [Ride] and [Driver]: nothing is mutated in place; cancelling a
/// reservation creates a new copy via [copyWith] so history remains intact.
class Reservation {
  const Reservation({
    required this.id,
    required this.ride,
    required this.reservedAt,
    this.seatsReserved = 1,
    this.status = ReservationStatus.active,
  });

  /// Unique reservation identifier.
  final String id;

  /// Snapshot of the ride at the time of reservation (or after cancellation).
  final Ride ride;

  /// Timestamp when the student confirmed the reservation.
  final DateTime reservedAt;

  /// Number of seats booked in this reservation.
  final int seatsReserved;

  /// Current state (`active` or `cancelled`).
  final ReservationStatus status;

  /// `true` when the seat reservation is still active.
  bool get isActive => status == ReservationStatus.active;

  /// `true` when the reservation was cancelled.
  bool get isCancelled => status == ReservationStatus.cancelled;

  /// Total cost for the reserved seats in this entry.
  double get totalPrice => ride.pricePerSeat * seatsReserved;

  /// Returns a copy with only the given fields replaced.
  Reservation copyWith({
    Ride? ride,
    int? seatsReserved,
    ReservationStatus? status,
  }) {
    return Reservation(
      id: id,
      ride: ride ?? this.ride,
      reservedAt: reservedAt,
      seatsReserved: seatsReserved ?? this.seatsReserved,
      status: status ?? this.status,
    );
  }
}
