import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shoplite/core/theme/app_radius.dart';
import 'package:shoplite/core/theme/app_sizes.dart';
import 'package:shoplite/core/theme/app_spacing.dart';
import 'package:shoplite/core/theme/app_theme_colors.dart';
import 'package:shoplite/core/utils/money_formatter.dart';
import 'package:shoplite/features/products/domain/entities/product.dart';

/// One product in the grid: image, name, rating, price and Add to cart.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.onAddToCart,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.lgAll,
        boxShadow: context.appColors.cardShadow,
      ),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  0,
                ),
                child: _ProductImage(url: product.thumbnail),
              ),
              // Expanded: takes the height left over by the image and price.
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          product.title,
                          style: textTheme.labelLarge,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _Rating(rating: product.rating),
                    ],
                  ),
                ),
              ),
              // 8 px here + 4 px around the 48 px button = 12 px as designed.
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.sm,
                  AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      // Long prices shrink instead of being cut off.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          formatCents(product.discountedPriceCents),
                          style: textTheme.titleLarge?.copyWith(
                            color: context.appColors.accent,
                          ),
                        ),
                      ),
                    ),
                    _AddToCartButton(
                      onPressed: product.isOutOfStock ? null : onAddToCart,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  const _ProductImage({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: context.appColors.imageBackground,
          borderRadius: AppRadius.mdAll,
        ),
        child: CachedNetworkImage(
          imageUrl: url,
          fit: BoxFit.contain,
          errorWidget: (_, _, _) => const Icon(Icons.image_outlined),
        ),
      ),
    );
  }
}

class _Rating extends StatelessWidget {
  const _Rating({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    final value = rating.toStringAsFixed(1);

    return Row(
      children: [
        Icon(
          Icons.star,
          size: AppSizes.iconSm,
          color: context.appColors.accent,
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          value,
          semanticsLabel: 'Rated $value out of 5',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _AddToCartButton extends StatelessWidget {
  const _AddToCartButton({required this.onPressed});

  /// Null disables the button (out of stock).
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: 'Add to cart',
      icon: const Icon(Icons.add_shopping_cart_outlined),
      // Looks 40 px; `padded` keeps the tap area at 48 px.
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.padded,
        fixedSize: const Size.square(AppSizes.cardButton),
        minimumSize: const Size.square(AppSizes.cardButton),
        padding: EdgeInsets.zero,
        foregroundColor: Theme.of(context).colorScheme.primary,
        backgroundColor: context.appColors.imageBackground,
        disabledBackgroundColor: context.appColors.imageBackground,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.smAll),
      ),
    );
  }
}
