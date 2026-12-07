import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:covoit_campus/models/ride.dart';
import 'package:covoit_campus/models/ride_filter.dart';
import 'package:covoit_campus/screens/filter_screen.dart';
import 'package:covoit_campus/screens/post_ride_screen.dart';

/// Proves the two SCREEN RETURN FLOWS required by the PRD:
/// `Navigator.pop(context, result)` with the object the parent awaits.
void main() {
  testWidgets('Apply filters returns the edited RideFilter',
      (WidgetTester tester) async {
    RideFilter? popped;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (BuildContext context) {
            return ElevatedButton(
              onPressed: () async {
                popped = await Navigator.push<RideFilter>(
                  context,
                  MaterialPageRoute<RideFilter>(
                    builder: (_) => const FilterScreen(current: RideFilter()),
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

    // Two plain text fields: origin first, destination second.
    await tester.enterText(find.byType(TextField).at(0), 'Sousse');
    await tester.enterText(find.byType(TextField).at(1), 'Tunis');

    // Typing leaves the last field focused; drop focus so the next
    // programmatic scroll is not immediately undone by its caret.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();

    // The sort radios sit below the fold on the 800x600 test viewport.
    await tester.ensureVisible(find.text('Cheapest first'));
    await tester.pumpAndSettle();
    // One radio of the "Sort by" group.
    await tester.tap(find.text('Cheapest first'));
    await tester.pump();

    await tester.ensureVisible(find.text('Apply filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply filters'));
    await tester.pumpAndSettle();

    expect(popped, isNotNull);
    expect(popped!.origin, 'Sousse');
    expect(popped!.destination, 'Tunis');
    expect(popped!.sortBy, RideSortBy.cheapest);
    // Nothing was typed on the price slider -> "any price" stays null.
    expect(popped!.maxPrice, isNull);
    expect(popped!.minSeats, 1);
  });

  testWidgets('Reset clears every control back to the default filter',
      (WidgetTester tester) async {
    RideFilter? popped;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (BuildContext context) {
            return ElevatedButton(
              onPressed: () async {
                popped = await Navigator.push<RideFilter>(
                  context,
                  MaterialPageRoute<RideFilter>(
                    builder: (_) => FilterScreen(
                      current: RideFilter(
                        origin: 'Tunis',
                        maxPrice: 20,
                        minSeats: 3,
                        womenOnlyOnly: true,
                        sortBy: RideSortBy.cheapest,
                      ),
                    ),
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

    // The incoming filter seeded the fields...
    expect(find.widgetWithText(TextField, 'Tunis'), findsOneWidget);

    await tester.ensureVisible(find.text('Reset'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset'));
    await tester.pump();

    // ...and Reset empties them again.
    expect(find.widgetWithText(TextField, 'Tunis'), findsNothing);

    await tester.tap(find.text('Apply filters'));
    await tester.pumpAndSettle();

    expect(popped, isNotNull);
    expect(popped!.isDefault, isTrue);
  });

  testWidgets('Publishing an empty form shows errors and pops nothing',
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
                    builder: (_) => const PostRideScreen(),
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

    await tester.ensureVisible(find.text('Publish'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Publish'));
    await tester.pumpAndSettle();

    // Required text fields and both pickers report their own message.
    expect(find.text('Origin is required'), findsOneWidget);
    expect(find.text('Destination is required'), findsOneWidget);
    expect(find.text('Car model is required'), findsOneWidget);
    expect(find.text('Pick a departure date'), findsOneWidget);
    expect(find.text('Pick a departure time'), findsOneWidget);

    // The prefilled defaults (3 seats, 5 TND, +216...) are valid.
    expect(find.text('Pick at least 1 seat'), findsNothing);
    expect(find.text('Enter a price greater than 0'), findsNothing);

    // Nothing was returned to the board.
    expect(popped, isNull);
  });
}
