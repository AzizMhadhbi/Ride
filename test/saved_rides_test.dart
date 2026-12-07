import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:covoit_campus/models/driver.dart';
import 'package:covoit_campus/models/ride.dart';
import 'package:covoit_campus/screens/saved_rides_screen.dart';
import 'package:covoit_campus/widgets/compact_ride_card.dart';

/// PRD screen-5 contract: the saved list is editable there (long-press +
/// UNDO) and whatever it holds when the screen closes comes back to
/// HomeScreen through `Navigator.pop(context, rides)` — including when the
/// user leaves with the back button instead of an explicit action.
void main() {
  Ride buildRide(String id) => Ride(
        id: id,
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
        seatsAvailable: 3,
        pricePerSeat: 5,
        carModel: 'Volkswagen Golf',
        notes: '',
        allowsLuggage: true,
        womenOnly: false,
        musicAllowed: true,
        isRecurring: false,
        originLat: 35.73,
        originLng: 10.82,
        destLat: 35.82,
        destLng: 10.60,
      );

  testWidgets('long-press removes a saved ride and UNDO brings it back',
      (WidgetTester tester) async {
    final Ride ride = buildRide('s01');
    await tester.pumpWidget(
      MaterialApp(home: SavedRidesScreen(saved: <Ride>[ride])),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CompactRideCard), findsOneWidget);
    expect(find.text('Long-press a card to remove it.'), findsOneWidget);

    await tester.longPress(find.byType(CompactRideCard).first);
    await tester.pumpAndSettle();

    expect(find.byType(CompactRideCard), findsNothing);
    expect(find.text('Ride removed from your saved list'), findsOneWidget);

    await tester.tap(find.text('UNDO'));
    await tester.pumpAndSettle();

    expect(find.byType(CompactRideCard), findsOneWidget);
    await tester.pump(const Duration(seconds: 5)); // expire the SnackBar
  });

  testWidgets('leaving with the back button returns the current list',
      (WidgetTester tester) async {
    final Ride ride = buildRide('s02');
    List<Ride>? popped;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (BuildContext context) {
            return ElevatedButton(
              onPressed: () async {
                popped = await Navigator.push<List<Ride>>(
                  context,
                  MaterialPageRoute<List<Ride>>(
                    builder: (BuildContext context) =>
                        SavedRidesScreen(saved: <Ride>[ride]),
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
    expect(find.byType(CompactRideCard), findsOneWidget);

    // Remove it, then leave through the AppBar back button: the PopScope
    // must still hand the (now empty) list back.
    await tester.longPress(find.byType(CompactRideCard).first);
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(popped, isNotNull);
    expect(popped, isEmpty);
    await tester.pump(const Duration(seconds: 5)); // expire the SnackBar
  });

  testWidgets('an empty saved list shows the empty state',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SavedRidesScreen(saved: <Ride>[])),
    );
    await tester.pumpAndSettle();

    expect(find.text('No saved rides yet'), findsOneWidget);
    expect(find.byType(CompactRideCard), findsNothing);
  });
}
