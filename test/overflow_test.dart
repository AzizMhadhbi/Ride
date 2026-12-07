import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:covoit_campus/data/ride_repository.dart';
import 'package:covoit_campus/models/driver.dart';
import 'package:covoit_campus/models/reservation.dart';
import 'package:covoit_campus/models/ride.dart';
import 'package:covoit_campus/models/ride_filter.dart';
import 'package:covoit_campus/screens/filter_screen.dart';
import 'package:covoit_campus/screens/home_screen.dart';
import 'package:covoit_campus/screens/post_ride_screen.dart';
import 'package:covoit_campus/screens/reservations_screen.dart';
import 'package:covoit_campus/screens/ride_detail_screen.dart';
import 'package:covoit_campus/screens/saved_rides_screen.dart';
import 'package:covoit_campus/theme/app_theme.dart';
import 'package:covoit_campus/widgets/ride_card.dart';

/// Section 4 of the redesign: no overflow at 360 dp and 1.3x text, in both
/// orientations, with deliberately long city names.
void main() {
  Future<void> pumpScreen(
    WidgetTester tester,
    Widget home, {
    required Size size,
    required double scale,
  }) async {
    // dpr 1 so physical == logical and the 360 dp breakpoint is exact.
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: home,
      ),
    );
    await tester.pumpAndSettle();
  }

  HomeScreen home() => HomeScreen(repository: _SeedRepository(<Ride>[_ride()]));

  const Size portrait = Size(360, 690);
  const Size landscape = Size(690, 360);

  testWidgets('home, portrait 360 dp @ 1.3x', (WidgetTester tester) async {
    await pumpScreen(tester, home(), size: portrait, scale: 1.3);
    expect(tester.takeException(), isNull);
    expect(find.byType(RideCard), findsWidgets);
  });

  testWidgets('home, portrait 360 dp @ 2.0x', (WidgetTester tester) async {
    await pumpScreen(tester, home(), size: portrait, scale: 2.0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home, landscape 690 x 360 @ 1.3x', (WidgetTester tester) async {
    await pumpScreen(tester, home(), size: landscape, scale: 1.3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('long city names ellipsize instead of overflowing',
      (WidgetTester tester) async {
    await pumpScreen(tester, home(), size: portrait, scale: 1);

    final Text origin = tester.widget<Text>(
      find.text('A very long origin city name').first,
    );
    expect(origin.overflow, TextOverflow.ellipsis);
    expect(origin.maxLines, 1);
  });

  testWidgets('ride detail, portrait 360 dp @ 1.3x',
      (WidgetTester tester) async {
    await pumpScreen(tester, RideDetailScreen(ride: _ride()),
        size: portrait, scale: 1.3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ride detail, portrait 360 dp @ 2.0x',
      (WidgetTester tester) async {
    await pumpScreen(tester, RideDetailScreen(ride: _ride()),
        size: portrait, scale: 2.0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('post a ride, portrait 360 dp @ 1.3x',
      (WidgetTester tester) async {
    await pumpScreen(tester, const PostRideScreen(),
        size: portrait, scale: 1.3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('post a ride, portrait 360 dp @ 2.0x',
      (WidgetTester tester) async {
    await pumpScreen(tester, const PostRideScreen(),
        size: portrait, scale: 2.0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('filters, portrait 360 dp @ 1.3x',
      (WidgetTester tester) async {
    await pumpScreen(tester, const FilterScreen(current: RideFilter()),
        size: portrait, scale: 1.3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('filters, portrait 360 dp @ 2.0x',
      (WidgetTester tester) async {
    await pumpScreen(tester, const FilterScreen(current: RideFilter()),
        size: portrait, scale: 2.0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('saved rides grid, portrait 360 dp @ 1.0x',
      (WidgetTester tester) async {
    await pumpScreen(tester, _saved(), size: portrait, scale: 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('saved rides, portrait 360 dp @ 1.3x (list fallback)',
      (WidgetTester tester) async {
    await pumpScreen(tester, _saved(), size: portrait, scale: 1.3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('saved rides, portrait 360 dp @ 2.0x (list fallback)',
      (WidgetTester tester) async {
    await pumpScreen(tester, _saved(), size: portrait, scale: 2.0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('saved rides, landscape 690 x 360 @ 1.3x',
      (WidgetTester tester) async {
    await pumpScreen(tester, _saved(), size: landscape, scale: 1.3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ride detail, landscape 690 x 360 @ 1.3x',
      (WidgetTester tester) async {
    await pumpScreen(tester, RideDetailScreen(ride: _ride()),
        size: landscape, scale: 1.3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('post a ride, landscape 690 x 360 @ 1.3x',
      (WidgetTester tester) async {
    await pumpScreen(tester, const PostRideScreen(),
        size: landscape, scale: 1.3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('filters, landscape 690 x 360 @ 1.3x',
      (WidgetTester tester) async {
    await pumpScreen(tester, const FilterScreen(current: RideFilter()),
        size: landscape, scale: 1.3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reservations, portrait 360 dp @ 1.3x',
      (WidgetTester tester) async {
    await pumpScreen(tester, _reservations(), size: portrait, scale: 1.3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reservations, portrait 360 dp @ 2.0x',
      (WidgetTester tester) async {
    await pumpScreen(tester, _reservations(), size: portrait, scale: 2.0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reservations, landscape 690 x 360 @ 1.3x',
      (WidgetTester tester) async {
    await pumpScreen(tester, _reservations(), size: landscape, scale: 1.3);
    expect(tester.takeException(), isNull);
  });
}

ReservationsScreen _reservations() => ReservationsScreen(
      reservations: <Reservation>[
        Reservation(
          id: 'r1',
          ride: _ride(),
          reservedAt: DateTime(2026, 12, 7, 10, 15),
          seatsReserved: 1,
        ),
        Reservation(
          id: 'r2',
          ride: _ride(),
          reservedAt: DateTime(2026, 12, 6, 18, 0),
          seatsReserved: 1,
          status: ReservationStatus.cancelled,
        ),
      ],
    );

SavedRidesScreen _saved() => SavedRidesScreen(
      saved: <Ride>[_ride(), _ride(), _ride(), _ride()],
    );

/// Repository that serves a fixed list instead of the bundled JSON asset.
class _SeedRepository extends RideRepository {
  const _SeedRepository(this._seed);

  final List<Ride> _seed;

  @override
  Future<List<Ride>> loadRides() async => List<Ride>.of(_seed);
}

/// One ride with long city names and every option enabled, so the layout is
/// tested at its widest content.
Ride _ride() => Ride(
      id: 'o01',
      driver: const Driver(
        id: 'd1',
        name: 'Ahmed Ben Salah',
        phone: '+21620123456',
        avatarAsset: 'assets/images/avatar_1.png',
        university: 'ISSAT Sousse',
        rating: 4.8,
        isVerified: true,
      ),
      origin: 'A very long origin city name',
      destination: 'Another very long destination',
      departureTime: DateTime(2026, 12, 7, 7, 30),
      seatsAvailable: 1,
      pricePerSeat: 12,
      carModel: 'Volkswagen Golf',
      notes: 'Near the pharmacy, behind the campus gate.',
      allowsLuggage: true,
      womenOnly: true,
      musicAllowed: true,
      isRecurring: true,
      originLat: 35.73,
      originLng: 10.82,
      destLat: 35.82,
      destLng: 10.60,
    );
