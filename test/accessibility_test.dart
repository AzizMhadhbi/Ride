import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:covoit_campus/data/ride_repository.dart';
import 'package:covoit_campus/models/driver.dart';
import 'package:covoit_campus/models/ride.dart';
import 'package:covoit_campus/screens/home_screen.dart';
import 'package:covoit_campus/screens/ride_detail_screen.dart';
import 'package:covoit_campus/screens/saved_rides_screen.dart';
import 'package:covoit_campus/theme/app_theme.dart';
import 'package:covoit_campus/widgets/amenity_indicator.dart';
import 'package:covoit_campus/widgets/compact_ride_card.dart';
import 'package:covoit_campus/widgets/ride_card.dart';
import 'package:covoit_campus/widgets/seats_indicator.dart';

/// Section 3 of the redesign: screen-reader labels, 48 dp targets, labelled
/// icon-only controls and no information that relies on colour alone.
void main() {
  final Ride ride = _ride();

  Future<void> pumpHome(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomeScreen(repository: _SeedRepository(<Ride>[ride])),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('every icon-only action has a 48dp target and a tooltip',
      (WidgetTester tester) async {
    await pumpHome(tester);

    final Finder iconButtons = find.byType(IconButton);
    expect(iconButtons, findsWidgets);
    for (int i = 0; i < iconButtons.evaluate().length; i++) {
      final Size size = tester.getSize(iconButtons.at(i));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }

    expect(find.byTooltip('Open saved rides'), findsOneWidget);
    expect(find.byTooltip('Open my reservations'), findsOneWidget);
    expect(find.byTooltip('Open filters'), findsOneWidget);
    expect(find.byTooltip('Post a ride'), findsOneWidget);
    expect(tester.getSize(find.byType(FloatingActionButton)).height,
        greaterThanOrEqualTo(48));
  });

  testWidgets('quick chips keep a 48dp target and a non-colour selection mark',
      (WidgetTester tester) async {
    await pumpHome(tester);

    final Finder chipFinder =
        find.widgetWithText(FilterChip, 'Women only');
    expect(tester.getSize(chipFinder).height, greaterThanOrEqualTo(48));

    final FilterChip off = tester.widget<FilterChip>(chipFinder);
    expect(off.selected, isFalse);
    expect(off.showCheckmark, isTrue, reason: 'selection must not be colour only');

    await tester.tap(chipFinder);
    await tester.pumpAndSettle();

    final FilterChip on = tester.widget<FilterChip>(chipFinder);
    expect(on.selected, isTrue);
    expect(on.showCheckmark, isTrue);
    // The visible "Clear filters" action is the text alternative to the tint.
    expect(find.text('Clear filters'), findsWidgets);
  });

  testWidgets('a board card is ONE labelled element with the full summary',
      (WidgetTester tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();

    await pumpHome(tester);
    final String label = tester
        .getSemantics(find.byType(RideCard).first)
        .getSemanticsData()
        .label;

    expect(label, contains('Msaken'));
    expect(label, contains('Sousse'));
    expect(label, contains('5 TND'));
    expect(label, contains('Last seat'));
    expect(label, contains('Ahmed Ben Salah'));
    expect(label, contains('women only'));
    expect(label, contains('luggage allowed'));
    handle.dispose();
  });

  testWidgets('seat urgency uses words + a warning icon, never colour alone',
      (WidgetTester tester) async {
    await pumpHome(tester);

    expect(find.byType(SeatsIndicator), findsWidgets);
    expect(find.text('Last seat'), findsWidgets);
    expect(find.byIcon(Icons.warning_amber_rounded), findsWidgets);
  });

  testWidgets('women-only and luggage indicators are labelled and tipped',
      (WidgetTester tester) async {
    await pumpHome(tester);

    expect(find.byType(AmenityIndicator), findsWidgets);
    expect(find.byTooltip('Women only'), findsWidgets);
    expect(find.byTooltip('Luggage allowed'), findsWidgets);
  });

  testWidgets('a saved card is ONE labelled element that says "saved"',
      (WidgetTester tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: SavedRidesScreen(saved: <Ride>[ride]),
      ),
    );
    await tester.pumpAndSettle();

    final String label = tester
        .getSemantics(find.byType(CompactRideCard).first)
        .getSemanticsData()
        .label;
    expect(label, contains('Msaken'));
    expect(label, contains('Sousse'));
    expect(label, contains('saved'));
    handle.dispose();
  });

  testWidgets('detail actions are visible text buttons with 48dp targets',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: RideDetailScreen(ride: ride),
      ),
    );
    await tester.pumpAndSettle();

    for (final String label in <String>[
      'Call driver',
      'WhatsApp',
      'SMS',
      'Open route in Maps',
      'Share ride',
    ]) {
      expect(find.text(label), findsOneWidget);
    }

    for (final Finder button in <Finder>[
      find.byType(OutlinedButton),
      find.byType(TextButton),
    ]) {
      for (int i = 0; i < button.evaluate().length; i++) {
        expect(tester.getSize(button.at(i)).height,
            greaterThanOrEqualTo(48));
      }
    }

    final Size reserve = tester.getSize(
      find.widgetWithText(ElevatedButton, 'Reserve a seat'),
    );
    expect(reserve.height, greaterThanOrEqualTo(48));
  });
}

/// Repository that serves a fixed list instead of the bundled JSON asset.
class _SeedRepository extends RideRepository {
  const _SeedRepository(this._seed);

  final List<Ride> _seed;

  @override
  Future<List<Ride>> loadRides() async => List<Ride>.of(_seed);
}

/// One ride with every accessibility-relevant state switched on.
Ride _ride() => Ride(
      id: 'a01',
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
      seatsAvailable: 1,
      pricePerSeat: 5,
      carModel: 'Volkswagen Golf',
      notes: 'Near the pharmacy.',
      allowsLuggage: true,
      womenOnly: true,
      musicAllowed: true,
      isRecurring: true,
      originLat: 35.73,
      originLng: 10.82,
      destLat: 35.82,
      destLng: 10.60,
    );
