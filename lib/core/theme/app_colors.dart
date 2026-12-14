import 'package:material_ui/material_ui.dart';

/// Raw color palette from DESIGN.md.
///
/// Widgets should not read these directly: use `Theme.of(context).colorScheme`
/// or `context.appColors`, so the color switches with light and dark mode.
/// Only the theme files in core/theme use this class.
abstract final class AppColors {
  // Light palette.
  static const Color primary = Color(0xFF3D5AFE);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color accent = Color(0xFFFF7A00);
  static const Color background = Color(0xFFF7F8FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF111827);
  static const Color onSurfaceVariant = Color(0xFF6B7280);
  static const Color outline = Color(0xFFE5E7EB);
  static const Color imageBackground = Color(0xFFF1F3F6);
  static const Color success = Color(0xFF16A34A);
  static const Color error = Color(0xFFDC2626);

  // Dark palette.
  static const Color darkPrimary = Color(0xFF8C9EFF);
  static const Color darkAccent = Color(0xFFFFA040);
  static const Color darkBackground = Color(0xFF0F1115);
  static const Color darkSurface = Color(0xFF1A1D23);
  static const Color darkOnSurface = Color(0xFFF3F4F6);
  static const Color darkOnSurfaceVariant = Color(0xFF9CA3AF);
  static const Color darkOutline = Color(0xFF2A2E35);
  static const Color darkSuccess = Color(0xFF4ADE80);
  static const Color darkError = Color(0xFFF87171);

  /// Text and icons on accent badges ("UP TO 20% OFF", cart count).
  static const Color onAccent = Color(0xFFFFFFFF);

  /// Card shadow: black at 6% (0x0F = 15 = 6% of 255).
  static const Color shadow = Color(0x0F000000);

  /// Opacity for tinted backgrounds: status chips and the error alert
  /// use their color at 10%, e.g. `success.withValues(alpha: tintOpacity)`.
  static const double tintOpacity = 0.10;
}
