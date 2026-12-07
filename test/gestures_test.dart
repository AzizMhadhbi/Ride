import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:covoit_campus/data/ride_repository.dart';
import 'package:covoit_campus/models/driver.dart';
import 'package:covoit_campus/models/ride.dart';
import 'package:covoit_campus/screens/home_screen.dart';
import 'package:covoit_campus/screens/ride_detail_screen.dart';
import 'package:covoit_campus/widgets/ride_card.dart';

/// PRD gesture contract, verified end to end on the real board:
/// tap -> detail, long-press -> bookmark + SnackBar, swipe -> hide + UNDO,
/// double-tap -> quick-save with the animated heart.
void main() {
  /// Pumps the board and waits until the rides are on screen.
  ///
  /// The board is given an in-memory repository instead of the bundled JSON:
  /// `rootBundle` cannot be used by several tests in one file (Flutter's
  /// `flutter/assets` mock handler is cleared after each test), so tests that
  /// only care about gestures must not depend on it.
  Future<void> pumpBoard(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(repository: _InMemoryRepository(_rides())),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(RideCard), findsWidgets);
  }

  testWidgets('tap on a card opens the detail screen', (WidgetTester tester) async {
    await pumpBoard(tester);

    await tester.tap(find.byType(RideCard).first);
    // RideCard also handles a double-tap, so a single tap is only dispatched
    // once the 300 ms double-tap deadline expires — pump past it explicitly
    // (pumpAndSettle alone can return while that timer is still pending).
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.byType(RideDetailScreen), findsOneWidget);
    expect(find.text('Reserve a seat'), findsOneWidget);
  });

  testWidgets('long-press bookmarks the ride and confirms with a SnackBar',
      (WidgetTester tester) async {
    await pumpBoard(tester);

    await tester.longPress(find.byType(RideCard).first);
    await tester.pumpAndSettle();
    // Long-press is dispatched immediately, but pump past the (unused)
    // double-tap deadline anyway so no timer is left pending at the end.
    await tester.pump(const Duration(milliseconds: 400));

    final RideCard card = tester.widget<RideCard>(find.byType(RideCard).first);
    expect(card.isSaved, isTrue);
    expect(find.text('Ride saved to your list'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5)); // let the SnackBar expire
  });

  testWidgets('swipe hides the ride and UNDO puts it back',
      (WidgetTester tester) async {
    // Tall viewport: the branded header + ticket cards mean the default
    // 800x600 test surface only builds two cards, which would make a
    // before/after widget count meaningless.
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await pumpBoard(tester);
    final int before = tester.widgetList<RideCard>(find.byType(RideCard)).length;

    await tester.fling(
      find.byType(RideCard).first,
      const Offset(-500, 0),
      1000,
    );
    await tester.pumpAndSettle();

    expect(find.text('Ride hidden from the board'), findsOneWidget);
    expect(
      tester.widgetList<RideCard>(find.byType(RideCard)).length,
      before - 1,
    );

    await tester.tap(find.text('UNDO'));
    await tester.pumpAndSettle();

    expect(
      tester.widgetList<RideCard>(find.byType(RideCard)).length,
      before,
      reason: 'UNDO must restore the swipe-hidden ride',
    );

    await tester.pump(const Duration(seconds: 5)); // let the SnackBar expire
  });

  testWidgets('double-tap quick-saves with the animated heart overlay',
      (WidgetTester tester) async {
    await pumpBoard(tester);

    // flutter_test has no doubleTap() helper: two taps 50 ms apart (well
    // inside the 300 ms double-tap deadline) are recognised as a pair, and
    // the single-tap callback stays quiet while the pair is still possible.
    final Offset center = tester.getCenter(find.byType(RideCard).first);
    await tester.tapAt(center);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(center);
    await tester.pump(); // start the heart animation

    final RideCard card = tester.widget<RideCard>(find.byType(RideCard).first);
    expect(card.isSaved, isTrue, reason: 'double-tap only ever ADDS');
    expect(card.showHeartOverlay, isTrue, reason: 'the heart must animate in');
    expect(find.text('Ride saved to your list'), findsOneWidget);

    // The overlay hides itself after 700 ms; pump past it so the delayed
    // callback runs inside the test (no pending Timer at the end).
    await tester.pump(const Duration(milliseconds: 800));
    final RideCard settled =
        tester.widget<RideCard>(find.byType(RideCard).first);
    expect(settled.showHeartOverlay, isFalse);

    await tester.pump(const Duration(seconds: 5)); // let the SnackBar expire
  });

  testWidgets('every icon-only button on the board exposes a tooltip',
      (WidgetTester tester) async {
    await pumpBoard(tester);

    final List<IconButton> iconButtons =
        tester.widgetList<IconButton>(find.byType(IconButton)).toList();
    expect(iconButtons, isNotEmpty);
    for (final IconButton button in iconButtons) {
      expect(button.tooltip, isNotNull, reason: 'icon-only buttons need one');
    }
    expect(find.byTooltip('Open filters'), findsOneWidget);
    expect(find.byTooltip('Open saved rides'), findsOneWidget);
    expect(find.byTooltip('Post a ride'), findsOneWidget);
  });

  testWidgets('quick filter chips reflect the real filter state',
      (WidgetTester tester) async {
    await pumpBoard(tester);

    FilterChip chip() => tester.widget<FilterChip>(
          find.widgetWithText(FilterChip, 'Women only'),
        );

    expect(chip().selected, isFalse);

    await tester.tap(find.text('Women only'));
    await tester.pumpAndSettle();

    expect(chip().selected, isTrue, reason: 'chip must follow the filter');
    expect(find.text('Clear filters'), findsWidgets);
  });

  testWidgets('board survives 360 dp width and 200% text scale',
      (WidgetTester tester) async {
    // 360 x 690 logical pixels at density 3.
    tester.view.physicalSize = const Size(1080, 2070);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        builder: (BuildContext context, Widget? child) {
          return MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          );
        },
        home: HomeScreen(repository: _InMemoryRepository(_rides())),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull, reason: 'no overflow allowed');
    expect(find.byType(RideCard), findsWidgets);
  });

  testWidgets('board survives a phone in landscape', (WidgetTester tester) async {
    // 690 x 360 logical pixels: the same phone rotated.
    tester.view.physicalSize = const Size(2070, 1080);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(repository: _InMemoryRepository(_rides())),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull, reason: 'no overflow in landscape');
    expect(find.byType(RideCard), findsWidgets);
  });
}

/// Repository that serves a fixed list instead of `assets/data/rides.json`.
///
/// Returns a FRESH copy on every call, exactly like the real repository does:
/// the board mutates the list it receives (swipe to hide, undo), so handing
/// out the same instance twice would leak state from one test into the next.
class _InMemoryRepository extends RideRepository {
  const _InMemoryRepository(this._seed);

  final List<Ride> _seed;

  @override
  Future<List<Ride>> loadRides() async => List<Ride>.of(_seed);
}

/// Three realistic rides, enough for every gesture test of the board.
List<Ride> _rides() => <Ride>[
      _buildRide(
        id: 'g01',
        origin: 'Msaken',
        destination: 'Sousse',
        price: 5,
        day: 8,
      ),
      _buildRide(
        id: 'g02',
        origin: 'Sousse',
        destination: 'Monastir',
        price: 8,
        day: 9,
      ),
      _buildRide(
        id: 'g03',
        origin: 'Kairouan',
        destination: 'Sfax',
        price: 14,
        day: 10,
      ),
    ];

/// One fully populated ride for the gesture tests.
Ride _buildRide({
  required String id,
  required String origin,
  required String destination,
  required double price,
  required int day,
}) {
  return Ride(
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
    origin: origin,
    destination: destination,
    departureTime: DateTime(2026, 12, day, 7, 30),
    seatsAvailable: 3,
    pricePerSeat: price,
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
}
