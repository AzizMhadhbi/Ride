import 'package:material_ui/material_ui.dart';

import '../models/reservation.dart';
import '../models/ride.dart';
import '../theme/app_theme.dart';
import '../utils/app_strings.dart';
import '../utils/formatters.dart';
import '../utils/navigation.dart';
import '../utils/snackbar.dart';
import '../utils/spacing.dart';
import '../widgets/driver_avatar.dart';
import '../widgets/empty_state.dart';
import '../widgets/price_badge.dart';
import '../widgets/rating_stars.dart';
import '../widgets/route_ticket.dart';
import '../widgets/section_header.dart';

/// SCREEN 6 — student's reserved seats and reservation history.
///
/// StatefulWidget because it works on a LOCAL copy of the reservations list:
/// cancellations happen here first and the up-to-date list is handed back to
/// HomeScreen with `Navigator.pop(context, reservations)` via [PopScope], so
/// any released seat is restored on the board in one go.
class ReservationsScreen extends StatefulWidget {
  const ReservationsScreen({super.key, required this.reservations});

  /// Current reservations list owned by [HomeScreen].
  final List<Reservation> reservations;

  @override
  State<ReservationsScreen> createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends State<ReservationsScreen> {
  late final List<Reservation> _reservations;

  @override
  void initState() {
    super.initState();
    _reservations = List<Reservation>.of(widget.reservations);
  }

  /// Hands the CURRENT list back to HomeScreen.
  void _pop() => Navigator.pop(context, List<Reservation>.of(_reservations));

  List<Reservation> get _activeReservations =>
      _reservations.where((Reservation r) => r.isActive).toList();

  int get _activeSeatsCount => _activeReservations.fold<int>(
        0,
        (int sum, Reservation r) => sum + r.seatsReserved,
      );

  double get _activeTotalPrice => _activeReservations.fold<double>(
        0,
        (double sum, Reservation r) => sum + r.totalPrice,
      );

  /// Opens the ride detail screen for an active reservation.
  Future<void> _openRide(Reservation reservation) async {
    await pushRideDetail(context, reservation.ride);
  }

  /// Confirms cancellation, marks the entry cancelled in history, and updates
  /// the ride's seat count so HomeScreen can release the seat back.
  Future<void> _cancelReservation(Reservation reservation) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text(AppStrings.cancelDialogTitle),
          content: const Text(AppStrings.cancelDialogMessage),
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

    if (confirmed != true || !mounted) return;

    setState(() {
      final int index =
          _reservations.indexWhere((Reservation r) => r.id == reservation.id);
      if (index != -1) {
        _reservations[index] = reservation.copyWith(
          status: ReservationStatus.cancelled,
          ride: reservation.ride.copyWith(
            seatsAvailable:
                reservation.ride.seatsAvailable + reservation.seatsReserved,
          ),
        );
      }
    });
    showSnack(context, AppStrings.reservationCancelledMsg);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) _pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            AppStrings.myReservations,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: SafeArea(
          child: _reservations.isEmpty
              ? const EmptyState(
                  title: AppStrings.noReservationsTitle,
                  subtitle: AppStrings.noReservationsSubtitle,
                )
              : _content(),
        ),
      ),
    );
  }

  Widget _content() {
    final List<Reservation> active = _activeReservations;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _SummaryBanner(
            activeSeats: _activeSeatsCount,
            totalPrice: _activeTotalPrice,
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(
            title: AppStrings.reservedSeatsTitle,
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (active.isEmpty)
            const _EmptyActiveNote()
          else
            ...active.map(
              (Reservation reservation) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: _ActiveReservationCard(
                  reservation: reservation,
                  onViewRide: () => _openRide(reservation),
                  onCancel: () => _cancelReservation(reservation),
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          const SectionHeader(
            title: AppStrings.reservationHistoryTitle,
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: AppSpacing.sm),
          ..._reservations.map(
            (Reservation reservation) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _HistoryRowCard(reservation: reservation),
            ),
          ),
        ],
      ),
    );
  }
}

/// Top summary card showing total active seats reserved and total TND.
///
/// Stateless: purely presentational, derives nothing beyond the totals passed.
class _SummaryBanner extends StatelessWidget {
  const _SummaryBanner({
    required this.activeSeats,
    required this.totalPrice,
  });

  final int activeSeats;
  final double totalPrice;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    const List<FontFeature> tabular = <FontFeature>[
      FontFeature.tabularFigures(),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  AppStrings.totalSeatsLabel,
                  style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(Icons.event_seat, size: 20, color: colors.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      Formatters.seats(activeSeats),
                      style: text.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: tabular,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  AppStrings.totalCostLabel,
                  style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.xs),
                PriceBadge(price: totalPrice),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Quiet bordered message shown when every past reservation was cancelled.
///
/// Stateless: only renders static copy.
class _EmptyActiveNote extends StatelessWidget {
  const _EmptyActiveNote();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(AppTheme.radiusButton),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.info_outline, size: 18, color: colors.onSurfaceVariant),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              AppStrings.noActiveReservations,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Active reserved-seat card with RouteTicket, driver line, and actions.
///
/// Stateless: delegates ride opening and cancellation to parent callbacks.
class _ActiveReservationCard extends StatelessWidget {
  const _ActiveReservationCard({
    required this.reservation,
    required this.onViewRide,
    required this.onCancel,
  });

  final Reservation reservation;
  final VoidCallback onViewRide;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final Ride ride = reservation.ride;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final Color stripColor =
        ride.womenOnly ? AppTheme.violet : colors.primary;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 4,
            child: ColoredBox(color: stripColor),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md + 2,
              AppSpacing.md + 2,
              AppSpacing.md + 2,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                RouteTicket(ride: ride),
                const SizedBox(height: AppSpacing.md),
                Divider(height: 1, color: colors.outlineVariant),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: <Widget>[
                    DriverAvatar(driver: ride.driver, size: 32),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        ride.driver.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    RatingStars(rating: ride.driver.rating),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppTheme.radiusChip),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.event_seat,
                            size: 14,
                            color: colors.primary,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Flexible(
                            child: Text(
                              '${Formatters.seats(reservation.seatsReserved)} reserved',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.labelMedium?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${AppStrings.bookedLabel} · '
                      '${Formatters.relativeDate(reservation.reservedAt)} · '
                      '${Formatters.time(reservation.reservedAt)}',
                      style: text.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: <Widget>[
                    OutlinedButton.icon(
                      onPressed: onViewRide,
                      icon: const Icon(Icons.directions_car_outlined, size: 18),
                      label: const Text(AppStrings.viewRide),
                    ),
                    TextButton.icon(
                      onPressed: onCancel,
                      style: TextButton.styleFrom(
                        foregroundColor: AppTheme.danger,
                      ),
                      icon: const Icon(Icons.cancel_outlined, size: 18),
                      label: const Text(AppStrings.cancelReservation),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Chronological history item for any reservation (active or cancelled).
///
/// Stateless: renders the immutable [Reservation] as a single accessible element.
class _HistoryRowCard extends StatelessWidget {
  const _HistoryRowCard({required this.reservation});

  final Reservation reservation;

  @override
  Widget build(BuildContext context) {
    final Ride ride = reservation.ride;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final bool active = reservation.isActive;
    final String statusLabel =
        active ? AppStrings.statusActive : AppStrings.statusCancelled;
    final IconData statusIcon =
        active ? Icons.check_circle_outline : Icons.cancel_outlined;
    final Color statusColor = active ? colors.primary : colors.onSurfaceVariant;

    return Semantics(
      label: '${ride.origin} to ${ride.destination}, '
          '${Formatters.relativeDate(ride.departureTime)} at '
          '${Formatters.time(ride.departureTime)}, '
          '${Formatters.seats(reservation.seatsReserved)}, '
          '${Formatters.price(reservation.totalPrice)}, '
          '$statusLabel',
      excludeSemantics: true,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      ride.routeLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(statusIcon, size: 16, color: statusColor),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        statusLabel,
                        style: text.labelMedium?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${Formatters.relativeDate(ride.departureTime)} · '
                '${Formatters.time(ride.departureTime)} · '
                '${ride.driver.name}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  PriceBadge(price: reservation.totalPrice, compact: true),
                  Text(
                    '${Formatters.seats(reservation.seatsReserved)} · '
                    '${AppStrings.bookedLabel} '
                    '${Formatters.relativeDate(reservation.reservedAt)} '
                    '${Formatters.time(reservation.reservedAt)}',
                    style: text.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
