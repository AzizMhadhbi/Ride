import 'package:material_ui/material_ui.dart';

import '../models/reservation.dart';
import '../models/ride.dart';
import '../models/ride_filter.dart';
import '../screens/filter_screen.dart';
import '../screens/post_ride_screen.dart';
import '../screens/reservations_screen.dart';
import '../screens/ride_detail_screen.dart';
import '../screens/saved_rides_screen.dart';

/// Every `Navigator.push` of the app lives in this one file, which makes the
/// PRD contract explicit in a single place:
///
/// * the FULL model object travels into the screen as a constructor argument,
/// * the screen returns its result with `Navigator.pop(context, result)`,
/// * `null` always means "the user backed out, change nothing".
///
/// Screens stay free of navigation code and therefore of the `await` +
/// `mounted` ceremony that comes with it.

/// Screen 2 — ride details.
///
/// Returns the ride with one seat less when the user reserves a seat,
/// otherwise `null`.
Future<Ride?> pushRideDetail(BuildContext context, Ride ride) {
  return Navigator.push<Ride>(
    context,
    MaterialPageRoute<Ride>(
      builder: (BuildContext context) => RideDetailScreen(ride: ride),
    ),
  );
}

/// Screen 3 — the "Post a ride" form; returns the brand-new [Ride] or `null`.
Future<Ride?> pushPostRide(BuildContext context) {
  return Navigator.push<Ride>(
    context,
    MaterialPageRoute<Ride>(
      builder: (BuildContext context) => const PostRideScreen(),
    ),
  );
}

/// Screen 4 — filters; returns the edited [RideFilter] or `null`.
Future<RideFilter?> pushFilters(BuildContext context, RideFilter current) {
  return Navigator.push<RideFilter>(
    context,
    MaterialPageRoute<RideFilter>(
      builder: (BuildContext context) => FilterScreen(current: current),
    ),
  );
}

/// Screen 5 — saved rides; returns the list as it stands when the screen
/// closes (after removals and any seat reserved there) or `null`.
Future<List<Ride>?> pushSavedRides(BuildContext context, List<Ride> saved) {
  return Navigator.push<List<Ride>>(
    context,
    MaterialPageRoute<List<Ride>>(
      builder: (BuildContext context) => SavedRidesScreen(saved: saved),
    ),
  );
}

/// Screen 6 — student's reserved seats and reservation history; returns the
/// updated list when the screen closes (with any cancellations) or `null`.
Future<List<Reservation>?> pushReservations(
  BuildContext context,
  List<Reservation> reservations,
) {
  return Navigator.push<List<Reservation>>(
    context,
    MaterialPageRoute<List<Reservation>>(
      builder: (BuildContext context) =>
          ReservationsScreen(reservations: reservations),
    ),
  );
}
