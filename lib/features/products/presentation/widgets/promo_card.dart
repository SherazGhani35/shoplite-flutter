import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shoplite/core/theme/app_radius.dart';
import 'package:shoplite/core/theme/app_sizes.dart';
import 'package:shoplite/core/theme/app_spacing.dart';
import 'package:shoplite/core/theme/app_theme_colors.dart';
import 'package:shoplite/features/products/presentation/providers/category_providers.dart';
import 'package:shoplite/features/products/presentation/providers/promo_providers.dart';

/// Promo banner. Explore selects its category on Home.
class PromoCard extends ConsumerWidget {
  const PromoCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final banner = ref.watch(promoBannerProvider);
    // Null while loading or after an error: the badge is hidden.
    final discount = ref.watch(promoDiscountProvider).value;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: colorScheme.outline),
        boxShadow: context.appColors.cardShadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (discount != null && discount > 0) ...[
                  _DiscountBadge(percent: discount),
                  const SizedBox(height: AppSpacing.xs),
                ],
                Text(banner.title, style: textTheme.titleLarge),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  banner.subtitle,
                  style: textTheme.labelLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xxl),
          OutlinedButton(
            onPressed: () => ref
                .read(selectedCategoryProvider.notifier)
                .select(banner.categorySlug),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, AppSizes.chipHeight),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              shape: const RoundedRectangleBorder(
                borderRadius: AppRadius.smAll,
              ),
            ),
            child: const Text('Explore'),
          ),
        ],
      ),
    );
  }
}

class _DiscountBadge extends StatelessWidget {
  const _DiscountBadge({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: context.appColors.accent,
        borderRadius: AppRadius.smAll,
      ),
      child: Text(
        'UP TO $percent% OFF',
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: context.appColors.onAccent),
      ),
    );
  }
}
