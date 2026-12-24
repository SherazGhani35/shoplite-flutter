import 'package:shoplite/features/products/domain/entities/promo_banner.dart';

/// Promo content kept in the app, because DummyJSON has no banner endpoint.
class PromoLocalDataSource {
  const PromoLocalDataSource();

  PromoBanner getBanner() => const PromoBanner(
    title: 'Smartphone deals',
    subtitle: 'Top-rated phones at lower prices this week.',
    categorySlug: 'smartphones',
  );
}
