import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shoplite/core/theme/app_colors.dart';
import 'package:shoplite/core/theme/app_sizes.dart';
import 'package:shoplite/core/theme/app_text_styles.dart';
import 'package:shoplite/core/theme/app_theme.dart';
import 'package:shoplite/core/theme/app_theme_colors.dart';
import 'package:shoplite/main.dart';

/// Puts [child] in a MaterialApp with [theme], centered so it keeps its own size.
Widget _wrap(ThemeData theme, Widget child) {
  return MaterialApp(
    theme: theme,
    home: Scaffold(
      body: Center(child: SizedBox(width: 300, child: child)),
    ),
  );
}

void main() {
  group('Light theme', () {
    final theme = AppTheme.light;

    test('uses the DESIGN.md light colors', () {
      expect(theme.brightness, Brightness.light);
      expect(theme.colorScheme.primary, AppColors.primary);
      expect(theme.colorScheme.surface, AppColors.surface);
      expect(theme.colorScheme.onSurface, AppColors.onSurface);
      expect(theme.colorScheme.outline, AppColors.outline);
      expect(theme.colorScheme.error, AppColors.error);
      expect(theme.scaffoldBackgroundColor, AppColors.background);
    });

    test('has the light AppThemeColors extension', () {
      final colors = theme.extension<AppThemeColors>();
      expect(colors, isNotNull);
      expect(colors!.accent, AppColors.accent);
      expect(colors.success, AppColors.success);
      expect(colors.cardShadow, isNotEmpty);
    });
  });

  group('Dark theme', () {
    final theme = AppTheme.dark;

    test('uses the DESIGN.md dark colors', () {
      expect(theme.brightness, Brightness.dark);
      expect(theme.colorScheme.primary, AppColors.darkPrimary);
      expect(theme.colorScheme.surface, AppColors.darkSurface);
      expect(theme.colorScheme.onSurface, AppColors.darkOnSurface);
      expect(theme.colorScheme.error, AppColors.darkError);
      expect(theme.scaffoldBackgroundColor, AppColors.darkBackground);
    });

    test('has the dark AppThemeColors extension with no card shadow', () {
      final colors = theme.extension<AppThemeColors>();
      expect(colors, isNotNull);
      expect(colors!.accent, AppColors.darkAccent);
      expect(colors.cardShadow, isEmpty);
    });
  });

  test('text theme uses the DESIGN.md sizes and line heights', () {
    final text = AppTheme.light.textTheme;
    expect(text.headlineSmall!.fontSize, 24);
    expect(text.headlineSmall!.fontSize! * text.headlineSmall!.height!, 32);
    expect(text.titleMedium!.fontWeight, FontWeight.w600);
    expect(text.bodyLarge!.fontSize, 16);
    expect(text.labelLarge!.fontSize, 14);
    expect(text.bodySmall!.fontSize, 12);
    expect(text.bodyLarge!.fontFamily, AppTextStyles.fontFamily);
  });

  group('Component sizes', () {
    testWidgets('FilledButton is 52 tall and fills the width', (tester) async {
      await tester.pumpWidget(
        _wrap(
          AppTheme.light,
          FilledButton(onPressed: () {}, child: const Text('Log in')),
        ),
      );
      expect(tester.getSize(find.byType(FilledButton)), const Size(300, 52));
    });

    testWidgets('TextField is 52 tall', (tester) async {
      await tester.pumpWidget(
        _wrap(
          AppTheme.light,
          const TextField(
            decoration: InputDecoration(
              hintText: 'Enter your username',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(TextField)).height,
        AppSizes.inputHeight,
      );
    });

    testWidgets('ChoiceChip is 36 tall without the tap-target padding', (
      tester,
    ) async {
      // shrinkWrap removes the invisible padding Flutter adds to reach a
      // 48 px tap target, so we measure only the visible chip.
      final theme = AppTheme.light.copyWith(
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      );
      await tester.pumpWidget(
        _wrap(
          theme,
          Center(
            child: ChoiceChip(
              label: const Text('Beauty'),
              selected: false,
              onSelected: (_) {},
            ),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(ChoiceChip)).height,
        AppSizes.chipHeight,
      );
    });
  });

  testWidgets('ShopLiteApp starts with the app theme', (tester) async {
    // LoginScreen reads providers, so the app needs a ProviderScope like in main.dart.
    await tester.pumpWidget(const ProviderScope(child: ShopLiteApp()));
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme, AppTheme.light);
    expect(app.darkTheme, AppTheme.dark);
    expect(app.themeMode, ThemeMode.system);
  });
}
