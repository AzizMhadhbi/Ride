import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/ride.dart';
import '../theme/app_theme.dart';
import '../utils/app_strings.dart';
import '../utils/formatters.dart';
import '../utils/spacing.dart';
import '../widgets/amenity_chip.dart';
import '../widgets/contact_buttons.dart';
import '../widgets/driver_tile.dart';
import '../widgets/primary_button.dart';
import '../widgets/ride_header.dart';
import '../widgets/ride_info_card.dart';
import '../widgets/section_card.dart';

/// SCREEN 2 — ride details.
///
/// StatelessWidget because nothing on this screen is mutated locally: the seat
/// count is only decremented when the user confirms, and the NEW ride object
/// is handed back to HomeScreen with `Navigator.pop(context, updatedRide)`.
/// All event handlers are private methods that receive the `BuildContext`.
class RideDetailScreen extends StatelessWidget {
  const RideDetailScreen({super.key, required this.ride});

  /// Full ride pushed by HomeScreen (never a copy: it is immutable).
  final Ride ride;

  // ======================================================= url_launcher ===

  /// Opens [uri] with the platform handler; on ANY failure shows a SnackBar
  /// with [failureMessage] (PRD: never crash on a missing app).
  Future<void> _open(Uri uri, String failureMessage, BuildContext context) async {
    try {
      final bool opened = await launchUrl(uri);
      if (opened) return; // success: leave immediately
    } catch (_) {
      // No dialler / WhatsApp installed, malformed URI, ... -> fall through.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(failureMessage)));
  }

  /// tel:+216XXXXXXXX
  Future<void> _callDriver(BuildContext context) {
    return _open(
      Uri.parse('tel:${ride.driver.phone}'),
      AppStrings.couldNotOpenCall,
      context,
    );
  }

  /// https://wa.me/`<number>`?text=`<message with route and time>`
  Future<void> _openWhatsapp(BuildContext context) {
    final String message = Uri.encodeComponent(
      'Hello ${ride.driver.name}! I saw your ride ${ride.routeLabel} on '
      '${Formatters.date(ride.departureTime)} at '
      '${Formatters.time(ride.departureTime)}. Is a seat still available?',
    );
    return _open(
      Uri.parse(
        'https://wa.me/${Formatters.digitsOnly(ride.driver.phone)}?text=$message',
      ),
      AppStrings.couldNotOpenWhatsapp,
      context,
    );
  }

  /// sms:+216XXXXXXXX
  Future<void> _openSms(BuildContext context) {
    return _open(
      Uri.parse('sms:${ride.driver.phone}'),
      AppStrings.couldNotOpenSms,
      context,
    );
  }

  /// Google Maps directions built from the four coordinates of the ride.
  Future<void> _openMaps(BuildContext context) {
    final Uri uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&origin=${ride.originLat},${ride.originLng}'
      '&destination=${ride.destLat},${ride.destLng}'
      '&travelmode=driving',
    );
    return _open(uri, AppStrings.couldNotOpenMaps, context);
  }

  // =========================================================== sharing ====

  /// Plain-text summary used by the system share sheet.
  String _shareText() {
    final StringBuffer buffer = StringBuffer()
      ..writeln(AppStrings.shareIntro)
      ..writeln(ride.routeLabel)
      ..writeln(
        '${Formatters.date(ride.departureTime)} · '
        '${Formatters.time(ride.departureTime)}',
      )
      ..writeln('${AppStrings.priceLabel}: ${Formatters.price(ride.pricePerSeat)}')
      ..writeln('${AppStrings.seatsLabel}: ${Formatters.seats(ride.seatsAvailable)}')
      ..writeln('${AppStrings.carLabel}: ${ride.carModel}')
      ..writeln(
        '${AppStrings.driverLabel}: ${ride.driver.name} (${ride.driver.phone})',
      );
    return buffer.toString();
  }

  /// Opens the OS share sheet (share_plus).
  Future<void> _shareRide(BuildContext context) async {
    try {
      await Share.share(_shareText(), subject: AppStrings.appName);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text(AppStrings.shareUnavailable)));
    }
  }

  // ======================================================== reservation ===

  /// Confirmation dialog, then returns ONE SEAT LESS to the previous screen.
  Future<void> _reserveSeat(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text(AppStrings.reserveDialogTitle),
          content: const Text(AppStrings.reserveDialogMessage),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(AppStrings.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(AppStrings.confirm),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return; // cancelled or dismissed -> do nothing
    if (!context.mounted) return;

    // THE RETURN FLOW: HomeScreen awaits this value and replaces the ride.
    Navigator.pop(
      context,
      ride.copyWith(seatsAvailable: ride.seatsAvailable - 1),
    );
  }

  // ============================================================= build ====

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.rideDetails)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Ticket hero: identical language to the card that was tapped.
              RideHeader(ride: ride),
              const SizedBox(height: AppSpacing.md),
              SectionCard(
                title: AppStrings.driverLabel,
                children: <Widget>[DriverTile(driver: ride.driver)],
              ),
              const SizedBox(height: AppSpacing.md),
              RideInfoCard(ride: ride),
              const SizedBox(height: AppSpacing.md),
              SectionCard(
                title: AppStrings.labelOptions,
                children: <Widget>[_options(context)],
              ),
              const SizedBox(height: AppSpacing.md),
              SectionCard(
                title: AppStrings.contactDriver,
                children: <Widget>[
                  ContactButtons(
                    onCall: () => _callDriver(context), // tel:
                    onWhatsapp: () => _openWhatsapp(context), // wa.me
                    onSms: () => _openSms(context), // sms:
                    onMaps: () => _openMaps(context), // Maps directions
                    onShare: () => _shareRide(context), // share_plus
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              // The ONE saffron action of the screen.
              PrimaryButton(
                icon: Icons.event_seat,
                label: ride.hasSeats ? AppStrings.reserveSeat : AppStrings.rideFull,
                onPressed: ride.hasSeats ? () => _reserveSeat(context) : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Active amenities only, so an option is never shown as "half on".
  Widget _options(BuildContext context) {
    final List<Widget> chips = <Widget>[
      if (ride.allowsLuggage)
        const AmenityChip(
          icon: Icons.luggage,
          label: AppStrings.luggage,
          highlighted: true,
        ),
      if (ride.womenOnly)
        const AmenityChip(
          icon: Icons.female,
          label: AppStrings.womenOnly,
          highlighted: true,
          color: AppTheme.violet,
        ),
      if (ride.musicAllowed)
        const AmenityChip(
          icon: Icons.music_note,
          label: AppStrings.music,
          highlighted: true,
        ),
      if (ride.isRecurring)
        const AmenityChip(
          icon: Icons.repeat,
          label: AppStrings.recurring,
          highlighted: true,
        ),
    ];

    if (chips.isEmpty) {
      return Text(
        AppStrings.noOptions,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      );
    }
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: chips,
    );
  }
}
