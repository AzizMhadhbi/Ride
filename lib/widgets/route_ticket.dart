import 'package:material_ui/material_ui.dart';

import '../models/ride.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/spacing.dart';
import 'price_badge.dart';

/// The signature element of Covoit Campus: a ticket-style route line.
///
/// Stateless: it only reads the immutable [Ride] it receives. The layout is
/// responsive on purpose — a wide card shows time | dotted route | price on a
/// single line, while a narrow card or a large system text scale stacks the
/// time/price row above the route so nothing can overflow.
class RouteTicket extends StatelessWidget {
  const RouteTicket({super.key, required this.ride, this.compact = false});

  /// Ride whose time, route and price are printed on the ticket.
  final Ride ride;

  /// Slightly tighter metrics, used by the compact saved-ride cards.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        // 1.3x text already needs more room than a phone gives the middle
        // column, so both a narrow card and a large scale go to the stacked
        // variant. This is what keeps 360 dp + big fonts overflow-free.
        final double textScale = MediaQuery.textScalerOf(context).scale(1);
        final bool stacked =
            constraints.maxWidth < 280 || textScale > 1.2;

        final Widget time = _TimeBlock(ride: ride, compact: compact);
        final Widget route = _DottedRoute(ride: ride, compact: compact);
        final Widget price = PriceBadge(price: ride.pricePerSeat, compact: compact);

        if (stacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(child: time),
                  const SizedBox(width: AppSpacing.sm),
                  price,
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              route,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            SizedBox(width: compact ? 62 : 82, child: time),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: route),
            const SizedBox(width: AppSpacing.md),
            price,
          ],
        );
      },
    );
  }
}

/// Departure time as the hero, with the relative date underneath.
///
/// Private: it is only meaningful inside [RouteTicket]. The digits use
/// tabular figures so every ticket in the list lines up.
class _TimeBlock extends StatelessWidget {
  const _TimeBlock({required this.ride, required this.compact});

  final Ride ride;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme text = theme.textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          Formatters.time(ride.departureTime),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.displaySmall?.copyWith(
            fontSize: compact ? 24 : null,
            color: theme.colorScheme.primary,
            fontFeatures: AppTheme.tabularFigures,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          Formatters.relativeDate(ride.departureTime),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

/// Origin and destination joined by a dotted line with a dot at each end.
///
/// Private: the line is drawn by a [CustomPainter] inside a [LayoutBuilder] so
/// it always spans exactly the width the card gives it (no hard-coded length).
class _DottedRoute extends StatelessWidget {
  const _DottedRoute({required this.ride, required this.compact});

  final Ride ride;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme text = theme.textTheme;
    final Color lineColor =
        ride.womenOnly ? AppTheme.violet : theme.colorScheme.primary;

    final TextStyle? cityStyle = (compact ? text.titleSmall : text.titleLarge)
        ?.copyWith(fontWeight: FontWeight.w600, fontFeatures: AppTheme.tabularFigures);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                ride.origin,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: cityStyle,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                ride.destination,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: cityStyle,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: <Widget>[
            _Dot(color: lineColor),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  return SizedBox(
                    height: 6,
                    child: CustomPaint(
                      size: Size(constraints.maxWidth, 6),
                      painter: _DottedLinePainter(color: lineColor),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            _Dot(color: lineColor),
          ],
        ),
      ],
    );
  }
}

/// Small filled circle marking one end of the dotted route.
class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

/// Paints evenly spaced dots across the available width.
///
/// `CustomPainter` is the only way to draw the dotted connector without an
/// extra package. It stops before the last dot so the line never spills over
/// the right-hand dot of the route row.
class _DottedLinePainter extends CustomPainter {
  const _DottedLinePainter({required this.color});

  /// Dot colour, matched to the edge strip of the card.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;

    const double radius = 1.4;
    const double gap = 3.2;
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final double step = radius * 2 + gap;
    for (double x = radius; x <= size.width - radius; x += step) {
      canvas.drawCircle(Offset(x, size.height / 2), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DottedLinePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
