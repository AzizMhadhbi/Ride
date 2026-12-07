import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:covoit_campus/data/ride_repository.dart';
import 'package:covoit_campus/models/driver.dart';
import 'package:covoit_campus/models/ride.dart';
import 'package:covoit_campus/screens/home_screen.dart';
import 'package:covoit_campus/theme/app_theme.dart';
import 'package:covoit_campus/widgets/ride_card.dart';

void main() {
  testWidgets('reservations screen shows empty state before any booking',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomeScreen(repository: _SeedRepository(<Ride>[_ride(seats: 3)])),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open my reservations'));
    await tester.pumpAndSettle();

    expect(find.text('My Reservations'), findsOneWidget);
    expect(find.text('No reservations yet'), findsOneWidget);
  });

  testWidgets(
      'reserving a seat records it in reserved seats and history, and cancelling restores the seat',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomeScreen(repository: _SeedRepository(<Ride>[_ride(seats: 3)])),
      ),
    );
    await tester.pumpAndSettle();

    // Reserve 1 seat via RideDetailScreen (pump past the 300 ms double-tap window).
    await tester.tap(find.byType(RideCard).first);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Reserve a seat'));
    await tester.tap(find.text('Reserve a seat'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    // Board now shows 2 seats; header badge shows 1 active reservation.
    expect(find.text('2 seats'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    // Open My Reservations.
    await tester.tap(find.byTooltip('Open my reservations'));
    await tester.pumpAndSettle();

    expect(find.text('Reserved seats'), findsOneWidget);
    expect(find.text('Reservation history'), findsOneWidget);
    expect(find.text('1 seat reserved'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);

    // Cancel the reservation.
    await tester.ensureVisible(find.text('Cancel seat'));
    await tester.tap(find.text('Cancel seat'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(find.text('No active seat reservations right now.'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);

    // Navigate back to HomeScreen and verify the seat is restored to 3 seats.
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('3 seats'), findsOneWidget);
  });
}

class _SeedRepository extends RideRepository {
  const _SeedRepository(this._seed);

  final List<Ride> _seed;

  @override
  Future<List<Ride>> loadRides() async => List<Ride>.of(_seed);
}

Ride _ride({required int seats}) => Ride(
      id: 'res_r01',
      driver: const Driver(
        id: 'd1',
        name: 'Ahmed Ben Salah',
        phone: '+21620123456',
        avatarAsset: 'assets/images/avatar_1.png',
        university: 'ISSAT Sousse',
        rating: 4.8,
        isVerified: true,
      ),
      origin: 'Msaken',
      destination: 'Sousse',
      departureTime: DateTime(2026, 12, 7, 7, 30),
      seatsAvailable: seats,
      pricePerSeat: 5,
      carModel: 'Volkswagen Golf',
      notes: 'Near the pharmacy.',
      allowsLuggage: true,
      womenOnly: false,
      musicAllowed: true,
      isRecurring: false,
      originLat: 35.73,
      originLng: 10.82,
      destLat: 35.82,
      destLng: 10.60,
    );
