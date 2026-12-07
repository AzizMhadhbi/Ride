/// The single spacing scale of the app, in logical pixels.
///
/// Every padding, gap and inset comes from here so the rhythm stays
/// consistent: 4 / 8 / 12 / 16 / 24. `xs` and `sm` are for chips and tight
/// rows, `md` is the standard gap between related elements, `lg` the screen
/// padding and `xl` the breathing room around a section.
abstract final class AppSpacing {
  /// 4 — inside a chip, between an icon and its label.
  static const double xs = 4;

  /// 8 — between closely related items.
  static const double sm = 8;

  /// 12 — gap between cards, default vertical rhythm.
  static const double md = 12;

  /// 16 — screen padding.
  static const double lg = 16;

  /// 24 — between sections.
  static const double xl = 24;

  /// Extra bottom padding so the floating action button never covers the
  /// last card of a list.
  static const double fabClearance = 96;
}
