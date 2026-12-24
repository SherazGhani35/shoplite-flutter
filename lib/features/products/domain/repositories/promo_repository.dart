import 'package:shoplite/features/products/domain/entities/promo_banner.dart';

/// Where Home gets its promo banner.
abstract interface class PromoRepository {
  PromoBanner getBanner();
}
