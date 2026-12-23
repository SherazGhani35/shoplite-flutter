import 'package:flutter_test/flutter_test.dart';
import 'package:shoplite/features/products/domain/entities/product.dart';

import '../../product_fixtures.dart';

void main() {
  group('discountedPriceCents', () {
    test('rounds to whole cents (9.99 at 10.48% off -> 8.94)', () {
      // 999 × 0.8952 = 894.3048 -> 894
      expect(buildProduct().discountedPriceCents, 894);
    });

    test('matches the design (1,199.99 at 10% off -> 1,079.99)', () {
      final product = buildProduct(priceCents: 119999, discountPercentage: 10);
      expect(product.discountedPriceCents, 107999);
    });

    test('equals the original price when there is no discount', () {
      final product = buildProduct(discountPercentage: 0);
      expect(product.discountedPriceCents, 999);
    });
  });

  group('discountCents', () {
    test('is original minus discounted price', () {
      // 999 - 894 = 105
      expect(buildProduct().discountCents, 105);
    });
  });

  group('isOutOfStock', () {
    test('is true only for outOfStock', () {
      final outOfStock = buildProduct(
        availabilityStatus: AvailabilityStatus.outOfStock,
      );
      final lowStock = buildProduct(
        availabilityStatus: AvailabilityStatus.lowStock,
      );

      expect(outOfStock.isOutOfStock, isTrue);
      expect(lowStock.isOutOfStock, isFalse);
    });
  });
}
