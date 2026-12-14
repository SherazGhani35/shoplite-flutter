import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_radius.dart';
import 'app_sizes.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';
import 'app_theme_colors.dart';

/// Light and dark [ThemeData] built from the tokens in core/theme.
///
/// Both themes share one builder ([_build]); only the colors differ.
/// Component themes are set here so screens can use plain Material widgets
/// (FilledButton, TextField, ChoiceChip, ...) and get the DESIGN.md look.
abstract final class AppTheme {
  static final ThemeData light = _build(
    const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      // Accent is the closest match to Material's "secondary" role.
      secondary: AppColors.accent,
      onSecondary: AppColors.onAccent,
      error: AppColors.error,
      onError: AppColors.onPrimary,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      onSurfaceVariant: AppColors.onSurfaceVariant,
      outline: AppColors.outline,
      outlineVariant: AppColors.outline,
      // Inverse colors are used by snackbars and the offline banner
      // (DESIGN.md: on-surface fill with light text).
      inverseSurface: AppColors.onSurface,
      onInverseSurface: AppColors.surface,
      inversePrimary: AppColors.darkPrimary,
      shadow: AppColors.shadow,
      // Material 3 tints raised surfaces with the primary color by default.
      // DESIGN.md has flat surfaces, so the tint is turned off.
      surfaceTint: Colors.transparent,
    ),
    AppColors.background,
    AppThemeColors.light,
  );

  static final ThemeData dark = _build(
    const ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.darkPrimary,
      // DESIGN.md has no dark on-primary. White on the light blue
      // dark-primary is hard to read, so text on it uses dark-background.
      onPrimary: AppColors.darkBackground,
      secondary: AppColors.darkAccent,
      onSecondary: AppColors.onAccent,
      error: AppColors.darkError,
      onError: AppColors.darkBackground,
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkOnSurface,
      onSurfaceVariant: AppColors.darkOnSurfaceVariant,
      outline: AppColors.darkOutline,
      outlineVariant: AppColors.darkOutline,
      inverseSurface: AppColors.darkOnSurface,
      onInverseSurface: AppColors.darkSurface,
      inversePrimary: AppColors.primary,
      shadow: Colors.transparent,
      surfaceTint: Colors.transparent,
    ),
    AppColors.darkBackground,
    AppThemeColors.dark,
  );

  static ThemeData _build(
    ColorScheme scheme,
    Color background,
    AppThemeColors appColors,
  ) {
    final textTheme = _textTheme(scheme);

    // Shared by text field borders.
    OutlineInputBorder border(Color color, [double? width]) =>
        OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(
            color: color,
            width: width ?? AppSizes.borderWidth,
          ),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: AppTextStyles.fontFamily,
      textTheme: textTheme,
      scaffoldBackgroundColor: background,
      // Keep sizes the same on every platform; desktop would otherwise use
      // a compact density and shrink buttons and fields.
      visualDensity: VisualDensity.standard,
      extensions: [appColors],
      iconTheme: IconThemeData(
        color: scheme.onSurfaceVariant,
        size: AppSizes.icon,
      ),

      // Material 3 gives every surface level its own shade. DESIGN.md has
      // one surface color, so cards, sheets and bars all use it explicitly.
      appBarTheme: AppBarThemeData(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTextStyles.title.copyWith(color: scheme.onSurface),
      ),

      // Primary button: full width, 52 tall, 12 radius.
      // Size.fromHeight means "infinite width, fixed height", so the button
      // fills its parent. Inside a Row, wrap it in Expanded.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: scheme.outline,
          disabledForegroundColor: scheme.onSurfaceVariant,
          minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
          textStyle: AppTextStyles.label,
          elevation: 0,
        ),
      ),

      // Secondary button: 52 tall, 12 radius, 1 px outline border.
      // Not full width by default; small uses like "Explore" set their own size.
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          backgroundColor: scheme.surface,
          minimumSize: const Size(AppSizes.minTapTarget, AppSizes.buttonHeight),
          side: BorderSide(color: scheme.outline),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
          textStyle: AppTextStyles.label,
        ),
      ),

      // Text links such as "Read more".
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: AppTextStyles.label,
        ),
      ),

      // Text field: 52 tall = 24 px body line + 14 px padding top and bottom.
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: (AppSizes.inputHeight - 24) / 2,
        ),
        hintStyle: AppTextStyles.body.copyWith(color: scheme.onSurfaceVariant),
        errorStyle: AppTextStyles.caption.copyWith(color: scheme.error),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        border: border(scheme.outline),
        enabledBorder: border(scheme.outline),
        disabledBorder: border(scheme.outline),
        focusedBorder: border(scheme.primary, AppSizes.focusedBorderWidth),
        errorBorder: border(scheme.error),
        focusedErrorBorder: border(scheme.error, AppSizes.focusedBorderWidth),
      ),

      // Category chip: 36 tall, 8 radius. Selected: primary fill, white text.
      // Unselected: surface fill, outline border. The WidgetState callbacks
      // pick a value depending on whether the chip is selected.
      chipTheme: ChipThemeData(
        color: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.surface,
        ),
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.outline,
          ),
        ),
        labelStyle: AppTextStyles.label.copyWith(
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.onPrimary
                : scheme.onSurface,
          ),
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.smAll),
        showCheckmark: false,
        // Chip draws its 1 px border inside the padding, so:
        // 1 border + 7 padding + 20 label line + 7 padding + 1 border = 36.
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm - AppSizes.borderWidth,
        ),
        labelPadding: EdgeInsets.zero,
        deleteIconColor: scheme.onSurfaceVariant,
      ),

      // Cards: surface fill, 16 radius, no Material elevation.
      // The soft shadow comes from context.appColors.cardShadow, because
      // Material elevation cannot produce the exact 0 2 8 / 6% shadow.
      cardTheme: CardThemeData(
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
      ),

      // Bottom sheet: surface fill, 24 px top corners, drag handle.
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        modalBackgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.xlTop),
        showDragHandle: true,
        dragHandleColor: scheme.outline,
      ),

      // Bottom navigation: surface fill, active item in primary,
      // inactive in on-surface-variant, no pill behind the active icon.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: AppSizes.icon,
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => AppTextStyles.label.copyWith(
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          ),
        ),
      ),

      // Badge: accent fill, white caption text.
      badgeTheme: BadgeThemeData(
        backgroundColor: appColors.accent,
        textColor: appColors.onAccent,
        textStyle: AppTextStyles.caption,
      ),

      dividerTheme: DividerThemeData(
        color: scheme.outline,
        thickness: AppSizes.borderWidth,
        space: AppSizes.borderWidth,
      ),

      // "Added to cart" snackbar: dark fill in light mode, light in dark mode.
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: AppTextStyles.label.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: scheme.inversePrimary,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.smAll),
      ),

      // Log out confirmation dialog.
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
        titleTextStyle: AppTextStyles.title.copyWith(color: scheme.onSurface),
        contentTextStyle: AppTextStyles.body.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
      ),
    );
  }

  /// Maps the five DESIGN.md styles onto Material's 15 text roles, so
  /// Material widgets that pick a role on their own still use our scale.
  static TextTheme _textTheme(ColorScheme scheme) {
    return const TextTheme(
      displayLarge: AppTextStyles.headline,
      displayMedium: AppTextStyles.headline,
      displaySmall: AppTextStyles.headline,
      headlineLarge: AppTextStyles.headline,
      headlineMedium: AppTextStyles.headline,
      headlineSmall: AppTextStyles.headline,
      titleLarge: AppTextStyles.title,
      titleMedium: AppTextStyles.title,
      titleSmall: AppTextStyles.label,
      bodyLarge: AppTextStyles.body,
      bodyMedium: AppTextStyles.body,
      bodySmall: AppTextStyles.caption,
      labelLarge: AppTextStyles.label,
      labelMedium: AppTextStyles.label,
      labelSmall: AppTextStyles.caption,
    ).apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);
  }
}
