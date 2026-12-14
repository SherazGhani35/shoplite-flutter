import 'package:material_ui/material_ui.dart';

/// Type scale from DESIGN.md. Inter is bundled in assets/fonts.
///
/// Flutter sets line height as a multiple of the font size, so
/// `height = lineHeight / fontSize` (for example 32 / 24 for headline).
///
/// No colors here: the theme adds them, so the same style works in light
/// and dark mode.
abstract final class AppTextStyles {
  static const String fontFamily = 'Inter';

  /// Screen titles. 24 / 32, Bold.
  static const TextStyle headline = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 32 / 24,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Section titles, product name on detail, prices, totals. 18 / 26, SemiBold.
  static const TextStyle title = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 26 / 18,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Paragraphs and input text. 16 / 24, Regular.
  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Buttons, chips, tabs, product names on cards. 14 / 20, Medium.
  static const TextStyle label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Hints, dates, helper text, version text. 12 / 16, Regular.
  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 16 / 12,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );
}
