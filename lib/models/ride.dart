import 'driver.dart';
import '../utils/app_strings.dart';

/// Immutable [Ride] model — the central object of the whole app.
///
/// Screens never modify a ride in place: they build a new one with
/// [copyWith] (e.g. reserving a seat) and hand it back through
/// `Navigator.pop(context, updatedRide)`.
class Ride {
  const Ride({
    required this.id,
    required this.driver,
    required this.origin,
    required this.destination,
    required this.departureTime,
    required this.seatsAvailable,
    required this.pricePerSeat,
    required this.carModel,
    required this.notes,
    required this.allowsLuggage,
    required this.womenOnly,
    required this.musicAllowed,
    required this.isRecurring,
    required this.originLat,
    required this.originLng,
    required this.destLat,
    required this.destLng,
  });

  /// Stable identifier, e.g. `"r01"`.
  final String id;

  /// The person offering the seats.
  final Driver driver;

  /// Departure city (e.g. `"Msaken"`).
  final String origin;

  /// Arrival city (e.g. `"Sousse"`).
  final String destination;

  /// Local date and time of departure.
  final DateTime departureTime;

  /// Seats still bookable. `0` means the ride is full.
  final int seatsAvailable;

  /// Price for ONE seat, in Tunisian dinar (TND).
  final double pricePerSeat;

  /// Free-text car description, e.g. `"Volkswagen Golf"`.
  final String carModel;

  /// Optional message from the driver (meeting point, remarks...).
  final String notes;

  final bool allowsLuggage;
  final bool womenOnly;
  final bool musicAllowed;
  final bool isRecurring;

  // Coordinates are only used to build the Google Maps directions link.
  final double originLat;
  final double originLng;
  final double destLat;
  final double destLng;

  /// Creates a [Ride] (and its nested [Driver]) from `assets/data/rides.json`.
  factory Ride.fromJson(Map<String, dynamic> json) {
    return Ride(
      id: json['id'] as String,
      driver: Driver.fromJson(json['driver'] as Map<String, dynamic>),
      origin: json['origin'] as String,
      destination: json['destination'] as String,
      // JSON stores an ISO-8601 string: "2026-12-07T07:30:00".
      departureTime: DateTime.parse(json['departureTime'] as String),
      seatsAvailable: json['seatsAvailable'] as int,
      pricePerSeat: (json['pricePerSeat'] as num).toDouble(),
      carModel: json['carModel'] as String,
      notes: json['notes'] as String,
      allowsLuggage: json['allowsLuggage'] as bool,
      womenOnly: json['womenOnly'] as bool,
      musicAllowed: json['musicAllowed'] as bool,
      isRecurring: json['isRecurring'] as bool,
      originLat: (json['originLat'] as num).toDouble(),
      originLng: (json['originLng'] as num).toDouble(),
      destLat: (json['destLat'] as num).toDouble(),
      destLng: (json['destLng'] as num).toDouble(),
    );
  }

  /// Creates the ride published by the "Post a ride" form (PRD §4.3).
  ///
  /// The form collects city NAMES, not GPS positions, so generic Tunis-area
  /// coordinates are used — enough for the "Open route in Maps" button to
  /// work. Options the form does not ask about get neutral defaults, and the
  /// microsecond id can never collide with one of the seed rides.
  factory Ride.fromForm({
    required String origin,
    required String destination,
    required DateTime departure,
    required int seats,
    required double price,
    required String car,
    required String driverPhone,
    required String notes,
    required bool womenOnly,
    required bool recurring,
  }) {
    return Ride(
      id: 'r${DateTime.now().microsecondsSinceEpoch}',
      driver: Driver(
        id: 'd_me',
        name: AppStrings.you,
        phone: driverPhone,
        avatarAsset: 'assets/images/avatar_3.png',
        university: AppStrings.yourCampus,
        rating: 5,
        isVerified: false,
      ),
      origin: origin,
      destination: destination,
      departureTime: departure,
      seatsAvailable: seats,
      pricePerSeat: price,
      carModel: car,
      notes: notes,
      womenOnly: womenOnly,
      isRecurring: recurring,
      allowsLuggage: false, // options not on the form keep neutral defaults
      musicAllowed: true,
      originLat: 36.8065,
      originLng: 10.1815,
      destLat: 36.7,
      destLng: 10.3,
    );
  }

  /// Converts the ride back to a JSON map (mirror of [fromJson]).
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'driver': driver.toJson(),
      'origin': origin,
      'destination': destination,
      'departureTime': departureTime.toIso8601String(),
      'seatsAvailable': seatsAvailable,
      'pricePerSeat': pricePerSeat,
      'carModel': carModel,
      'notes': notes,
      'allowsLuggage': allowsLuggage,
      'womenOnly': womenOnly,
      'musicAllowed': musicAllowed,
      'isRecurring': isRecurring,
      'originLat': originLat,
      'originLng': originLng,
      'destLat': destLat,
      'destLng': destLng,
    };
  }

  /// Returns a copy of this ride with only the given fields replaced.
  ///
  /// Used e.g. by "Reserve a seat": `ride.copyWith(seatsAvailable: ride.seatsAvailable - 1)`.
  Ride copyWith({
    String? id,
    Driver? driver,
    String? origin,
    String? destination,
    DateTime? departureTime,
    int? seatsAvailable,
    double? pricePerSeat,
    String? carModel,
    String? notes,
    bool? allowsLuggage,
    bool? womenOnly,
    bool? musicAllowed,
    bool? isRecurring,
    double? originLat,
    double? originLng,
    double? destLat,
    double? destLng,
  }) {
    return Ride(
      id: id ?? this.id,
      driver: driver ?? this.driver,
      origin: origin ?? this.origin,
      destination: destination ?? this.destination,
      departureTime: departureTime ?? this.departureTime,
      seatsAvailable: seatsAvailable ?? this.seatsAvailable,
      pricePerSeat: pricePerSeat ?? this.pricePerSeat,
      carModel: carModel ?? this.carModel,
      notes: notes ?? this.notes,
      allowsLuggage: allowsLuggage ?? this.allowsLuggage,
      womenOnly: womenOnly ?? this.womenOnly,
      musicAllowed: musicAllowed ?? this.musicAllowed,
      isRecurring: isRecurring ?? this.isRecurring,
      originLat: originLat ?? this.originLat,
      originLng: originLng ?? this.originLng,
      destLat: destLat ?? this.destLat,
      destLng: destLng ?? this.destLng,
    );
  }

  /// `"Msaken → Sousse"` — used in cards, dialogs and the share message.
  String get routeLabel => '$origin → $destination';

  /// `true` when at least one seat can still be reserved.
  bool get hasSeats => seatsAvailable > 0;
}
