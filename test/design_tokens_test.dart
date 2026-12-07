import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:covoit_campus/theme/app_theme.dart';
import 'package:covoit_campus/utils/spacing.dart';

/// Section 1 of the redesign: the palette, radii, type family and spacing
/// scale are tokens, not values scattered through widgets.
void main() {
  test('palette matches the agreed redesign colours', () {
    expect(AppTheme.tunisianBlue, const Color(0xFF1F4E79));
    expect(AppTheme.saffron, const Color(0xFFF2B544));
    expect(AppTheme.background, const Color(0xFFF6F8FB));
    expect(AppTheme.surface, const Color(0xFFFFFFFF));
    expect(AppTheme.border, const Color(0xFFE3E8EF));
    expect(AppTheme.textPrimary, const Color(0xFF14213D));
    expect(AppTheme.textSecondary, const Color(0xFF5B6577));
    expect(AppTheme.violet, const Color(0xFF7B5EA7));
  });

  test('radii are varied on purpose: cards 16, chips 8, buttons 12', () {
    expect(AppTheme.radiusCard, 16);
    expect(AppTheme.radiusChip, 8);
    expect(AppTheme.radiusButton, 12);
    expect(AppTheme.minTapTarget, 48);
  });

  test('one bundled font family, with a safe fallback list', () {
    expect(AppTheme.fontFamily, 'IBM Plex Sans Arabic');
    expect(AppTheme.fontFallback, isNotEmpty);
  });

  test('the spacing scale is the 4 / 8 / 12 / 16 / 24 rhythm', () {
    expect(AppSpacing.xs, 4);
    expect(AppSpacing.sm, 8);
    expect(AppSpacing.md, 12);
    expect(AppSpacing.lg, 16);
    expect(AppSpacing.xl, 24);
    expect(AppSpacing.fabClearance, greaterThanOrEqualTo(96));
  });

  test('light and dark themes share the font and stay flat (no elevation)', () {
    for (final ThemeData theme in <ThemeData>[
      AppTheme.light,
      AppTheme.dark,
    ]) {
      expect(theme.textTheme.bodyMedium?.fontFamily, AppTheme.fontFamily);
      expect(theme.cardTheme.elevation, 0);
      expect(theme.appBarTheme.elevation, 0);
      expect(theme.floatingActionButtonTheme.elevation, 0);
      expect(theme.chipTheme.elevation, 0);
    }
  });
}
