import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:shoplite/core/theme/app_sizes.dart';
import 'package:shoplite/core/theme/app_spacing.dart';

/// Two-column grid whose cells are exactly as tall as a product card.
class ProductGrid extends StatelessWidget {
  const ProductGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
  });

  static const _columns = 2;

  final int itemCount;
  final NullableIndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    // SliverLayoutBuilder gives the width the grid really has.
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final cardWidth =
            (constraints.crossAxisExtent - AppSpacing.itemGap) / _columns;

        return SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: _columns,
            crossAxisSpacing: AppSpacing.itemGap,
            mainAxisSpacing: AppSpacing.itemGap,
            mainAxisExtent: _cardHeight(context, cardWidth),
          ),
          itemCount: itemCount,
          itemBuilder: itemBuilder,
        );
      },
    );
  }

  // Square image + text + button. Text grows with the phone's font size.
  double _cardHeight(BuildContext context, double cardWidth) {
    final textTheme = Theme.of(context).textTheme;
    final scaler = MediaQuery.textScalerOf(context);
    double lineHeight(TextStyle style) =>
        scaler.scale(style.fontSize!) * style.height!;

    final image = AppSpacing.md + (cardWidth - 2 * AppSpacing.md);
    final name = AppSpacing.sm + 2 * lineHeight(textTheme.labelLarge!);
    final rating =
        AppSpacing.sm + max(AppSizes.iconSm, lineHeight(textTheme.bodySmall!));
    final price =
        2 * AppSpacing.sm +
        max(AppSizes.minTapTarget, lineHeight(textTheme.titleLarge!));

    // Round up, so tiny decimals never cause an overflow.
    return (image + name + rating + price).ceilToDouble();
  }
}
