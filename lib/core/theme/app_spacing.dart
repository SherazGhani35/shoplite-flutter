/// Spacing scale from DESIGN.md: an 8 px grid with 4 px for fine adjustments.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Left and right padding of every screen.
  static const double screenPadding = lg;

  /// Gap between sections of a screen.
  static const double sectionGap = xl;

  /// Gap between list items, and between product grid cells.
  static const double itemGap = md;
}
