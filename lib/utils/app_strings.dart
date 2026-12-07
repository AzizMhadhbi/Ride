/// Every user-visible string of the app, in English, kept in ONE file.
///
/// The PRD requires this so a later French/Arabic translation only means
/// editing this class (or adding `AppStringsFr`). Never hard-code a label in a
/// widget: reference it from here instead.
class AppStrings {
  AppStrings._(); // static-only class.

  // ---------------------------------------------------------------- titles --
  static const String appName = 'Covoit Campus';
  static const String rideBoard = 'Ride Board';
  static const String rideDetails = 'Ride Details';
  static const String postRide = 'Post a Ride';
  static const String filterRides = 'Filters';
  static const String savedRides = 'Saved Rides';

  // ------------------------------------------------------------------ home --
  static const String headerSubtitle = 'Rides from your campus';
  static const String searchHint = 'Where are you going?';
  static const String clearSearch = 'Clear search';
  static const String hideRide = 'Hide ride';
  static const String openFilters = 'Open filters';
  static const String openSaved = 'Open saved rides';
  static const String openReservations = 'Open my reservations';
  static const String chipToday = 'Today';
  static const String chipWomenOnly = 'Women only';
  static const String chipCheap = 'Under 10 TND';
  static const String fabLabel = 'Post a ride';
  static const String clearFilters = 'Clear filters';
  static const String noRidesTitle = 'No rides match your filters';
  static const String noRidesSubtitle =
      'Clear the filters or post your own ride.';
  static const String noSavedTitle = 'No saved rides yet';
  static const String noSavedSubtitle =
      'Long-press a ride card to bookmark it here.';
  static const String loading = 'Loading rides...';
  static const String loadError = 'Could not load the rides.';
  static const String loadErrorHint =
      'The ride data could not be read from the app files.';
  static const String retry = 'Retry';

  // ------------------------------------------------------- gesture feedback --
  static const String savedMsg = 'Ride saved to your list';
  static const String unsaveMsg = 'Ride removed from your list';
  static const String removedFromSaved = 'Ride removed from your saved list';
  static const String savedHint = 'Long-press a card to remove it.';
  static const String hiddenMsg = 'Ride hidden from the board';
  static const String undo = 'UNDO';
  static const String postedMsg = 'Your ride is now on the board';
  static const String reservedMsg = 'Seat reserved successfully';

  // ---------------------------------------------------------------- detail --
  static const String rideInfo = 'Ride info';
  static const String contactDriver = 'Contact the driver';
  static const String driverLabel = 'Driver';
  static const String verified = 'Verified';
  static const String verifiedDriver = 'Verified driver';
  static const String lastSeat = 'Last seat';
  static const String seatsFull = 'Full';
  static const String mapsLabel = 'Google Maps';
  static const String departureLabel = 'Departure';
  static const String priceLabel = 'Price per seat';
  static const String seatsLabel = 'Seats';
  static const String carLabel = 'Car';
  static const String notesLabel = 'Notes';
  static const String noNotes = 'No extra notes.';
  static const String luggage = 'Luggage allowed';
  static const String womenOnly = 'Women only';
  static const String music = 'Music allowed';
  static const String recurring = 'Recurring ride';
  static const String noOptions = 'No extra options for this ride.';
  static const String callDriver = 'Call driver';
  static const String whatsapp = 'WhatsApp';
  static const String sendSms = 'SMS';
  static const String openMaps = 'Open route in Maps';
  static const String shareRide = 'Share ride';
  static const String reserveSeat = 'Reserve a seat';
  static const String rideFull = 'Ride full';
  static const String reserveDialogTitle = 'Reserve a seat?';
  static const String reserveDialogMessage =
      'One seat will be removed from this ride. The driver confirms by phone.';
  static const String confirm = 'Confirm';
  static const String cancel = 'Cancel';
  static const String couldNotOpenCall = 'Could not open the phone dialer';
  static const String couldNotOpenWhatsapp = 'Could not open WhatsApp';
  static const String couldNotOpenSms = 'Could not open SMS';
  static const String couldNotOpenMaps = 'Could not open Google Maps';
  static const String shareUnavailable = 'Could not open the share sheet';

  // ----------------------------------------------------------- post a ride --
  static const String summaryTitle = 'Ride summary';
  static const String labelOrigin = 'Origin';
  static const String labelDestination = 'Destination';
  static const String labelPrice = 'Price per seat (TND)';
  static const String labelCar = 'Car model';
  static const String labelNotes = 'Notes';
  static const String labelPhone = 'Driver phone';
  static const String labelDate = 'Date';
  static const String labelTime = 'Time';
  static const String labelSeats = 'Seats available';
  static const String labelRideType = 'Ride type';
  static const String labelOptions = 'Options';
  static const String oneTime = 'One-time';
  static const String recurringRide = 'Recurring';
  static const String hintCity = 'e.g. Msaken';
  static const String hintCar = 'e.g. Volkswagen Golf';
  static const String hintNotes = 'Meeting point, remarks...';
  static const String hintPhone = '+21620123456';
  static const String notSet = 'Not set';
  static const String preview = 'Preview';
  static const String publish = 'Publish';
  static const String errOrigin = 'Origin is required';
  static const String errDestination = 'Destination is required';
  static const String errPrice = 'Enter a price greater than 0';
  static const String errCar = 'Car model is required';
  static const String errPhone = 'Enter a valid phone, e.g. +21620123456';
  static const String errDate = 'Pick a departure date';
  static const String errTime = 'Pick a departure time';
  static const String errSeats = 'Pick at least 1 seat';
  static const String errDateInPast = 'Choose a date in the future';
  static const String hintDeparture = 'e.g. 2026-12-20 08:30';
  static const String hintSeats = 'e.g. 3';
  static const String hintPrice = 'e.g. 5';
  static const String you = 'You';
  static const String yourCampus = 'Your campus';
  static const String womenOnlyHint = 'Only women can reserve a seat';
  static const String anyValue = 'Any';

  // ---------------------------------------------------------------- filter --
  static const String anyCity = 'Any city';
  static const String labelMaxPrice = 'Maximum price';
  static const String labelMinSeats = 'Minimum seats';
  static const String labelSortBy = 'Sort by';
  static const String sortEarliest = 'Earliest departure';
  static const String sortCheapest = 'Cheapest first';
  static const String reset = 'Reset';
  static const String apply = 'Apply filters';
  static const String womenOnlyFilter = 'Women-only rides only';

  // -------------------------------------------------------------- sections --
  static const String sectionRoute = 'Route';
  static const String sectionVehicle = 'Vehicle & contact';
  static const String sectionPreferences = 'Preferences';

  // ----------------------------------------------------------------- share --
  static const String shareIntro = 'Hey! I found this ride on Covoit Campus:';

  // ---------------------------------------------------------- reservations --
  static const String myReservations = 'My Reservations';
  static const String reservedSeatsTitle = 'Reserved seats';
  static const String reservationHistoryTitle = 'Reservation history';
  static const String noReservationsTitle = 'No reservations yet';
  static const String noReservationsSubtitle =
      'Open a ride and tap Reserve a seat to see your booked seats and history here.';
  static const String noActiveReservations =
      'No active seat reservations right now.';
  static const String statusActive = 'Active';
  static const String statusCancelled = 'Cancelled';
  static const String bookedLabel = 'Booked';
  static const String viewRide = 'View ride';
  static const String cancelReservation = 'Cancel seat';
  static const String cancelDialogTitle = 'Cancel reservation?';
  static const String cancelDialogMessage =
      'Your reserved seat will be released back to the ride.';
  static const String reservationCancelledMsg = 'Reservation cancelled';
  static const String totalSeatsLabel = 'Active seats';
  static const String totalCostLabel = 'Total';
}
