import 'package:flutter_test/flutter_test.dart';
import 'package:shoplite/features/products/domain/entities/product_page.dart';

import '../../product_fixtures.dart';

// A page with [count] products; only the numbers matter for hasMore.
ProductPage buildPage({
  required int skip,
  required int count,
  required int total,
}) {
  return ProductPage(
    products: List.generate(count, (_) => buildProduct()),
    total: total,
    skip: skip,
    limit: 20,
  );
}

void main() {
  group('hasMore', () {
    test('is true when more products are left', () {
      expect(buildPage(skip: 0, count: 20, total: 194).hasMore, isTrue);
    });

    test('is false on a short last page', () {
      // 180 + 14 = 194, nothing left
      expect(buildPage(skip: 180, count: 14, total: 194).hasMore, isFalse);
    });

    test('is false when nothing matches', () {
      expect(buildPage(skip: 0, count: 0, total: 0).hasMore, isFalse);
    });
  });
}
