import 'package:flutter_test/flutter_test.dart';
import 'package:shoplite/features/products/data/models/product_dto.dart';
import 'package:shoplite/features/products/domain/entities/product.dart';

// Same shape as one product from GET /products (shortened).
// `sku` is included on purpose: the DTO must ignore unknown keys.
Map<String, dynamic> buildJson() => {
  'id': 1,
  'title': 'Essence Mascara Lash Princess',
  'description': 'A popular mascara.',
  'category': 'beauty',
  'price': 9.99,
  'discountPercentage': 10.48,
  'rating': 2.56,
  'stock': 99,
  'brand': 'Essence',
  'sku': 'BEA-ESS-ESS-001',
  'availabilityStatus': 'In Stock',
  'thumbnail': 'https://cdn.dummyjson.com/thumbnail.webp',
  'images': ['https://cdn.dummyjson.com/1.webp'],
  'shippingInformation': 'Ships in 3-5 business days',
  'warrantyInformation': '1 week warranty',
  'returnPolicy': 'No return policy',
  'reviews': [
    {
      'rating': 3,
      'comment': 'Would not recommend!',
      'date': '2025-04-30T09:41:02.053Z',
      'reviewerName': 'Eleanor Collins',
      'reviewerEmail': 'eleanor.collins@x.dummyjson.com',
    },
  ],
};

// JSON -> DTO -> entity, the same path the app uses.
Product parse(Map<String, dynamic> json) =>
    ProductDto.fromJson(json).toEntity();

void main() {
  group('ProductDto.toEntity', () {
    test('maps the main fields and the review', () {
      final product = parse(buildJson());

      expect(product.id, 1);
      expect(product.title, 'Essence Mascara Lash Princess');
      expect(product.brand, 'Essence');
      expect(product.images, hasLength(1));
      expect(product.reviews.single.reviewerName, 'Eleanor Collins');
      expect(product.reviews.single.date.year, 2025);
    });

    test('rounds the price to cents instead of cutting it', () {
      // 19.99 * 100 is 1998.9999999999998, so toInt() would give 1998.
      final product = parse(buildJson()..['price'] = 19.99);

      expect(product.priceCents, 1999);
    });

    test('accepts a whole-number price', () {
      // JSON sends 10, not 10.0, so Dart reads an int.
      final product = parse(buildJson()..['price'] = 10);

      expect(product.priceCents, 1000);
    });

    test('keeps brand null when the API leaves it out', () {
      final product = parse(buildJson()..remove('brand'));

      expect(product.brand, isNull);
    });
  });

  group('availabilityStatus', () {
    // API text -> expected enum value.
    const cases = {
      'In Stock': AvailabilityStatus.inStock,
      'Low Stock': AvailabilityStatus.lowStock,
      'Out of Stock': AvailabilityStatus.outOfStock,
      'Something new': AvailabilityStatus.inStock,
    };

    // One test per entry, so a failure names the exact status.
    for (final MapEntry(key: text, value: status) in cases.entries) {
      test('"$text" becomes ${status.name}', () {
        final product = parse(buildJson()..['availabilityStatus'] = text);

        expect(product.availabilityStatus, status);
      });
    }
  });
}
