import 'package:material_ui/material_ui.dart';

import '../utils/spacing.dart';

/// Central design tokens and [ThemeData] for the whole app.
///
/// One palette (deep Tunisian blue + saffron), one bundled font and one type
/// scale, all defined here. Widgets read colours from this class or from
/// `Theme.of(context).colorScheme`; they never hard-code a hex value.
///
/// Contrast (WCAG, computed on the surface colour):
/// * [textPrimary] on [surface] ............ 16.0:1 (AAA)
/// * [textSecondary] on [surface] ..........  5.9:1 (AA body text)
/// * white on [tunisianBlue] ...............  8.5:1 (AAA)
/// * [textPrimary] on [saffron] ............  8.7:1 (AAA)
/// * white on [violet] .....................  5.2:1 (AA)
/// Saffron is therefore always paired with dark text, never with white.
class AppTheme {
  AppTheme._(); // static-only holder: never instantiated.

  // ------------------------------------------------------------- palette ---

  /// Primary: deep Tunisian blue (app bar, links, selected chips).
  static const Color tunisianBlue = Color(0xFF1F4E79);

  /// Accent: saffron. Reserved for the price badge, the single primary call to
  /// action of a screen and the "last seat" warning.
  static const Color saffron = Color(0xFFF2B544);

  /// Page background, a cool off-white.
  static const Color background = Color(0xFFF6F8FB);

  /// Card / sheet surface.
  static const Color surface = Color(0xFFFFFFFF);

  /// 1 dp hairline used for card, input and divider borders.
  static const Color border = Color(0xFFE3E8EF);

  /// Primary text.
  static const Color textPrimary = Color(0xFF14213D);

  /// Secondary text (dates, hints, metadata).
  static const Color textSecondary = Color(0xFF5B6577);

  /// Women-only accent: left edge strip and its icon.
  static const Color violet = Color(0xFF7B5EA7);

  /// Destructive actions and error text.
  static const Color danger = Color(0xFFB3261E);

  /// Slightly lifted blue used for primary elements in dark mode only.
  static const Color _blueOnDark = Color(0xFF7FB2E0);

  /// Dark-mode page background.
  static const Color _darkBackground = Color(0xFF0B1220);

  /// Dark-mode card surface.
  static const Color _darkSurface = Color(0xFF141C2B);

  // -------------------------------------------------------------- shapes ---

  /// Cards and large containers (deliberately the softest radius).
  static const double radiusCard = 16;

  /// Chips and small toggles (crisper than cards).
  static const double radiusChip = 8;

  /// Buttons and text fields.
  static const double radiusButton = 12;

  /// Dialogs sit one step above cards.
  static const double radiusDialog = 20;

  /// Card radius, kept for the widgets that still reference it directly.
  static const double radius = radiusCard;

  /// Material accessibility minimum for every tap target.
  static const double minTapTarget = 48;

  // ---------------------------------------------------------- typography ---

  /// Bundled family (see `assets/fonts/` and the `fonts:` block in pubspec).
  static const String fontFamily = 'IBM Plex Sans Arabic';

  /// Safe fallback: the app still renders before/without the font assets.
  static const List<String> fontFallback = <String>['Roboto', 'Segoe UI', 'sans-serif'];

  /// Tabular figures: times and prices keep aligned digits in every row.
  static const List<FontFeature> tabularFigures = <FontFeature>[FontFeature.tabularFigures()];

  /// The app type scale. Weights are intentional: heavy for the departure
  /// time, medium for titles, regular for body text.
  static const TextTheme _textTheme = TextTheme(
    // Hero numbers: the departure time.
    displaySmall: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, height: 1.1, letterSpacing: -0.5),
    headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, height: 1.2),
    // Section titles ("Driver", "Ride info").
    headlineSmall: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, height: 1.25),
    // City names on the ticket.
    titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, height: 1.25),
    // Driver name, dialog titles.
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.3),
    titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.3),
    bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, height: 1.4),
    bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 1.4),
    // Dates, hints, metadata.
    bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, height: 1.35),
    // Buttons and selected chips.
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.2),
    labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, height: 1.2),
    labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, height: 1.2),
  );

  // --------------------------------------------------------------- themes ---

  /// Light theme, used when the phone is in light mode.
  static ThemeData get light => _build(Brightness.light);

  /// Dark theme, used when the phone is in dark mode (same accents).
  static ThemeData get dark => _build(Brightness.dark);

  /// Builds the complete theme for one [brightness].
  static ThemeData _build(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;

    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: tunisianBlue,
      brightness: brightness,
    ).copyWith(
      primary: isDark ? _blueOnDark : tunisianBlue,
      onPrimary: isDark ? textPrimary : surface,
      secondary: saffron,
      onSecondary: textPrimary,
      tertiary: violet,
      onTertiary: surface,
      surface: isDark ? _darkSurface : surface,
      onSurface: isDark ? const Color(0xFFE7EBF3) : textPrimary,
      onSurfaceVariant: isDark ? const Color(0xFFA6B0C3) : textSecondary,
      outline: isDark ? const Color(0xFF3B4759) : border,
      outlineVariant: isDark ? const Color(0xFF2A3547) : border,
      error: danger,
    );

    final TextTheme text = _textTheme.apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFallback,
      textTheme: text,
      scaffoldBackgroundColor: isDark ? _darkBackground : background,
      iconTheme: IconThemeData(color: scheme.onSurfaceVariant, size: 20),
      appBarTheme: AppBarThemeData(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.headlineSmall,
        shape: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scheme.surface,
        hintStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md + 2),
        border: _inputBorder(scheme.outline),
        enabledBorder: _inputBorder(scheme.outline),
        focusedBorder: _inputBorder(scheme.primary, width: 2),
        errorBorder: _inputBorder(scheme.error),
        focusedErrorBorder: _inputBorder(scheme.error, width: 2),
        errorStyle: text.bodySmall?.copyWith(color: scheme.error),
      ),
      // Saffron = the ONE primary action of a screen.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(minTapTarget, minTapTarget),
          backgroundColor: saffron,
          foregroundColor: textPrimary,
          disabledBackgroundColor: scheme.outlineVariant,
          disabledForegroundColor: scheme.onSurfaceVariant,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          textStyle: text.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusButton),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(minTapTarget, minTapTarget),
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.outline),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          textStyle: text.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusButton),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(minTapTarget, minTapTarget),
          foregroundColor: scheme.primary,
          textStyle: text.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusButton),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: saffron,
        foregroundColor: textPrimary,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusButton + 4),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surface,
        selectedColor: isDark ? scheme.primary.withValues(alpha: 0.25) : tunisianBlue,
        side: BorderSide(color: scheme.outline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusChip),
        ),
        showCheckmark: true,
        checkmarkColor: scheme.onPrimary,
        labelStyle: text.labelLarge,
        secondaryLabelStyle: text.labelLarge?.copyWith(color: scheme.onPrimary),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        elevation: 0,
        pressElevation: 0,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusDialog),
        ),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: saffron,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusButton),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        space: 1,
        thickness: 1,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(radiusDialog),
          ),
        ),
      ),
    );
  }

  /// 1 dp input border, 2 dp when focused (`width`).
  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusButton),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
