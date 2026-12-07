import 'package:material_ui/material_ui.dart';

import '../models/driver.dart';
import '../theme/app_theme.dart';

/// Circular driver avatar: the bundled photo when it exists, otherwise the
/// driver's initials on a deterministic pastel circle.
///
/// Stateless: the colour is derived from [Driver.id] with a tiny stable hash,
/// so the same driver always gets the same circle across the board, the detail
/// screen and the saved-ride cards — no random colour on rebuild.
class DriverAvatar extends StatelessWidget {
  const DriverAvatar({super.key, required this.driver, this.size = 32});

  /// Driver whose photo / initials are shown.
  final Driver driver;

  /// Diameter of the circle.
  final double size;

  /// Six soft backgrounds that all keep [AppTheme.textPrimary] above 10:1.
  static const List<Color> _palette = <Color>[
    Color(0xFFDCE7F3), // blue
    Color(0xFFF6E7CF), // sand
    Color(0xFFE6E0F4), // lilac
    Color(0xFFD9EDE5), // mint
    Color(0xFFF3DFE1), // rose
    Color(0xFFE2E8F0), // slate
  ];

  /// Stable palette index for this driver (never depends on list order).
  Color get _background {
    int hash = 0;
    for (final int code in driver.id.codeUnits) {
      hash = (hash * 31 + code) & 0x7fffffff;
    }
    return _palette[hash % _palette.length];
  }

  /// "Sara Gharbi" -> "SG"; one-word names keep their first two letters.
  String get _initials {
    final List<String> parts = driver.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final Widget fallback = ColoredBox(
      color: _background,
      child: Center(
        child: Text(
          _initials,
          maxLines: 1,
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: size * 0.36,
            fontWeight: FontWeight.w600,
            fontFeatures: AppTheme.tabularFigures,
          ),
        ),
      ),
    );

    final String asset = driver.avatarAsset.trim();
    final Widget avatar = asset.isEmpty
        ? fallback
        : Image.asset(
            asset,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (BuildContext context, Object error, StackTrace? stack) =>
                fallback,
          );

    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: ClipOval(child: avatar),
      ),
    );
  }
}
