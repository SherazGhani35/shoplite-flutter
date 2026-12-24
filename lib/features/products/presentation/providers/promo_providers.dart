import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shoplite/features/products/data/providers/product_providers.dart';
import 'package:shoplite/features/products/data/providers/promo_repository_provider.dart';
import 'package:shoplite/features/products/domain/entities/promo_banner.dart';

/// The banner text. Local, so it is ready at once.
final promoBannerProvider = Provider<PromoBanner>(
  (ref) => ref.watch(promoRepositoryProvider).getBanner(),
);

/// The number in "UP TO X% OFF": the highest discount in the category.
final promoDiscountProvider = FutureProvider<int>((ref) async {
  final slug = ref.watch(promoBannerProvider).categorySlug;
  final page = await ref
      .watch(productRepositoryProvider)
      .getProductsByCategory(slug: slug, limit: 100, skip: 0);
  final highest = page.products.fold<double>(
    0,
    (highest, product) => max(highest, product.discountPercentage),
  );
  // floor: never promise more than the real discount.
  return highest.floor();
}, retry: (retryCount, error) => null);
