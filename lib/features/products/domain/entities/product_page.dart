import 'package:shoplite/features/products/domain/entities/product.dart';

/// One page of products from a list endpoint, used for infinite scroll.
class ProductPage {
  const ProductPage({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<Product> products;

  /// How many products match in total (all pages together).
  final int total;

  /// How many products came before this page.
  final int skip;

  /// Page size that was asked for.
  final int limit;

  // More pages exist while the loaded count is below total.
  bool get hasMore => skip + products.length < total;
}
