import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Colors that Material's [ColorScheme] has no slot for.
///
/// A [ThemeExtension] lives inside [ThemeData], so these colors switch with
/// light and dark mode just like `colorScheme.primary` does.
/// Read them in a widget with `context.appColors.accent`.
@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  const AppThemeColors({
    required this.accent,
    required this.onAccent,
    required this.success,
    required this.imageBackground,
    required this.skeleton,
    required this.cardShadow,
  });

  /// Prices, discount and sale badges, cart badge, rating stars, "Low Stock".
  final Color accent;

  /// Text on an [accent] fill.
  final Color onAccent;

  /// In stock, delivered, discount amounts.
  final Color success;

  /// Behind product images and illustration tiles.
  final Color imageBackground;

  /// Loading skeleton placeholders.
  final Color skeleton;

  /// Shadow under cards. Empty in dark mode: layers are separated by
  /// surface colors instead (DESIGN.md, Elevation).
  final List<BoxShadow> cardShadow;

  static const AppThemeColors light = AppThemeColors(
    accent: AppColors.accent,
    onAccent: AppColors.onAccent,
    success: AppColors.success,
    imageBackground: AppColors.imageBackground,
    skeleton: AppColors.imageBackground,
    // DESIGN.md: one soft shadow, x 0, y 2, blur 8, black at 6%.
    cardShadow: [
      BoxShadow(color: AppColors.shadow, offset: Offset(0, 2), blurRadius: 8),
    ],
  );

  static const AppThemeColors dark = AppThemeColors(
    accent: AppColors.darkAccent,
    onAccent: AppColors.onAccent,
    success: AppColors.darkSuccess,
    // DESIGN.md has no dark image-background, so this uses dark-outline:
    // it stands out from dark-surface cards, like the light grey does in light mode.
    imageBackground: AppColors.darkOutline,
    skeleton: AppColors.darkOutline,
    cardShadow: [],
  );

  // copyWith and lerp are required by ThemeExtension.

  @override
  AppThemeColors copyWith({
    Color? accent,
    Color? onAccent,
    Color? success,
    Color? imageBackground,
    Color? skeleton,
    List<BoxShadow>? cardShadow,
  }) {
    return AppThemeColors(
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      success: success ?? this.success,
      imageBackground: imageBackground ?? this.imageBackground,
      skeleton: skeleton ?? this.skeleton,
      cardShadow: cardShadow ?? this.cardShadow,
    );
  }

  /// Blends two themes; Flutter calls this to animate a theme change.
  @override
  AppThemeColors lerp(AppThemeColors? other, double t) {
    if (other == null) return this;
    return AppThemeColors(
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      success: Color.lerp(success, other.success, t)!,
      imageBackground: Color.lerp(imageBackground, other.imageBackground, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
      cardShadow: BoxShadow.lerpList(cardShadow, other.cardShadow, t)!,
    );
  }
}

/// Shortcut: `context.appColors` instead of
/// `Theme.of(context).extension<AppThemeColors>()!`.
extension AppThemeColorsX on BuildContext {
  AppThemeColors get appColors => Theme.of(this).extension<AppThemeColors>()!;
}
