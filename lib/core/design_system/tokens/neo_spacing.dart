/// NeoBut spacing, border width, corner radius, and touch-target tokens (`docs/design.md` §2).
abstract final class NeoSpacing {
  // 4pt / 8pt Spacing Grid
  static const double xxs = 2.0;
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double xxxl = 32.0;

  // Solid Ink Border Widths
  static const double borderThin = 1.5;
  static const double borderStandard = 2.0;
  static const double borderHeavy = 2.5;

  // Geometric Radii
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusPill = 999.0;

  // Accessibility
  static const double minTouchTarget = 48.0;
}
