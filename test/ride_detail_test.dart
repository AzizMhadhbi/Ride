import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:covoit_campus/models/driver.dart';
import 'package:covoit_campus/models/ride.dart';
import 'package:covoit_campus/screens/ride_detail_screen.dart';
import 'package:covoit_campus/widgets/primary_button.dart';

void main() {
  const Driver driver = Driver(
    id: 'd01',
    name: 'Ahmed Ben Salah',
    phone: '+21620123456',
    avatarAsset: 'assets/images/avatar_1.png',
    university: 'ISSAT Sousse',
    rating: 4.8,
    isVerified: true,
  );

  final Ride ride = Ride(
    id: 'r01',
    driver: driver,
    origin: 'Msaken',
    destination: 'Sousse',
    departureTime: DateTime(2026, 12, 7, 7, 30),
    seatsAvailable: 3,
    pricePerSeat: 5,
    carModel: 'Volkswagen Golf',
    notes: 'Near the pharmacy.',
    allowsLuggage: true,
    womenOnly: false,
    musicAllowed: true,
    isRecurring: true,
    originLat: 35.73,
    originLng: 10.82,
    destLat: 35.82,
    destLng: 10.60,
  );

  testWidgets('Confirming a reservation returns the ride with one seat less',
      (WidgetTester tester) async {
    Ride? popped;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (BuildContext context) {
            return ElevatedButton(
              onPressed: () async {
                popped = await Navigator.push<Ride>(
                  context,
                  MaterialPageRoute<Ride>(
                    builder: (_) => RideDetailScreen(ride: ride),
                  ),
                );
              },
              child: const Text('open'),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Msaken'), findsOneWidget);
    expect(find.text('Sousse'), findsOneWidget);
    expect(find.text('3 seats'), findsOneWidget);

    await tester.ensureVisible(find.text('Reserve a seat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reserve a seat'));
    await tester.pumpAndSettle();

    // Confirmation dialog must appear first.
    expect(find.text('Reserve a seat?'), findsOneWidget);

    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(popped, isNotNull);
    expect(popped!.seatsAvailable, 2); // 3 - 1
    expect(popped!.id, 'r01');
  });

  testWidgets('A full ride disables the reserve button', (WidgetTester tester) async {
    final Ride fullRide = ride.copyWith(seatsAvailable: 0);

    await tester.pumpWidget(
      MaterialApp(home: RideDetailScreen(ride: fullRide)),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(PrimaryButton));
    await tester.pumpAndSettle();

    // onPressed == null -> the button is drawn disabled by Material.
    // (The info row also says "Ride full", so we locate the BUTTON precisely.)
    final Finder fullButton = find.widgetWithText(ElevatedButton, 'Ride full');
    final ElevatedButton button = tester.widget<ElevatedButton>(fullButton);
    expect(button.onPressed, isNull);
    expect(find.text('Reserve a seat'), findsNothing);
  });
}
