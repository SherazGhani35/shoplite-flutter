import 'package:material_ui/material_ui.dart';
import 'package:shoplite/core/theme/app_radius.dart';
import 'package:shoplite/core/theme/app_sizes.dart';
import 'package:shoplite/core/theme/app_spacing.dart';
import 'package:shoplite/core/theme/app_theme_colors.dart';
import 'package:shoplite/core/widgets/skeleton_box.dart';
import 'package:shoplite/features/products/presentation/widgets/product_grid.dart';

/// The whole Home screen as grey blocks, for the first load.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading products',
      child: const CustomScrollView(
        physics: NeverScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.xl,
              AppSpacing.screenPadding,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                children: [
                  _HeaderSkeleton(),
                  SizedBox(height: AppSpacing.xl),
                  _SearchSkeleton(),
                  SizedBox(height: AppSpacing.xl),
                  _ChipsSkeleton(),
                  SizedBox(height: AppSpacing.xl + AppSpacing.xs),
                  _PromoSkeleton(),
                  SizedBox(height: AppSpacing.sectionGap),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SkeletonBox(width: 112, height: 24),
                      SkeletonBox(width: 48, height: 16),
                    ],
                  ),
                  SizedBox(height: AppSpacing.md),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
            sliver: ProductGridSkeleton(),
          ),
        ],
      ),
    );
  }
}

/// Four grey product cards, also used when the category changes.
class ProductGridSkeleton extends StatelessWidget {
  const ProductGridSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ProductGrid(
      itemCount: 4,
      itemBuilder: (_, _) => const _ProductCardSkeleton(),
    );
  }
}

class _HeaderSkeleton extends StatelessWidget {
  const _HeaderSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(width: 96, height: 12),
            SizedBox(height: AppSpacing.sm),
            SkeletonBox(width: 128, height: 28),
          ],
        ),
        ClipOval(
          child: SkeletonBox(width: AppSizes.avatar, height: AppSizes.avatar),
        ),
      ],
    );
  }
}

class _SearchSkeleton extends StatelessWidget {
  const _SearchSkeleton();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: AppSizes.inputHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: colorScheme.outline),
      ),
      child: const Row(
        children: [
          SkeletonBox(width: AppSizes.icon, height: AppSizes.icon),
          SizedBox(width: AppSpacing.md),
          SkeletonBox(width: 144, height: 16),
        ],
      ),
    );
  }
}

class _ChipsSkeleton extends StatelessWidget {
  const _ChipsSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: NeverScrollableScrollPhysics(),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          SkeletonBox(width: 64, height: AppSizes.chipHeight),
          SkeletonBox(width: 80, height: AppSizes.chipHeight),
          SkeletonBox(width: 96, height: AppSizes.chipHeight),
          SkeletonBox(width: 80, height: AppSizes.chipHeight),
          SkeletonBox(width: 80, height: AppSizes.chipHeight),
        ],
      ),
    );
  }
}

class _PromoSkeleton extends StatelessWidget {
  const _PromoSkeleton();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: colorScheme.outline),
        boxShadow: context.appColors.cardShadow,
      ),
      child: const Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 96, height: 20),
                SizedBox(height: AppSpacing.sm),
                SkeletonBox(width: 160, height: 24),
                SizedBox(height: AppSpacing.sm),
                SkeletonBox(width: 192, height: 16),
              ],
            ),
          ),
          SkeletonBox(width: 80, height: AppSizes.chipHeight),
        ],
      ),
    );
  }
}

class _ProductCardSkeleton extends StatelessWidget {
  const _ProductCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: AppRadius.lgAll,
        boxShadow: context.appColors.cardShadow,
      ),
      child: const Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: SkeletonBox(borderRadius: AppRadius.mdAll),
            ),
            SizedBox(height: AppSpacing.sm),
            SkeletonBox(width: double.infinity, height: 16),
            SizedBox(height: AppSpacing.sm),
            SkeletonBox(width: 108, height: 16),
            SizedBox(height: AppSpacing.sm),
            SkeletonBox(width: 40, height: 12),
            Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SkeletonBox(width: 64, height: 24),
                SkeletonBox(
                  width: AppSizes.cardButton,
                  height: AppSizes.cardButton,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
