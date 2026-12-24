import 'package:shoplite/features/products/domain/entities/category.dart';
import 'package:shoplite/features/products/domain/entities/product.dart';
import 'package:shoplite/features/products/domain/entities/product_page.dart';

/// What the app can ask for about products.
///
/// Notifiers depend only on this interface.
/// The data layer provides the real implementation, ProductRepositoryImpl.
/// Every method throws a Failure (from core/errors) when the request fails.
abstract interface class ProductRepository {
  /// One page of all products (GET /products).
  Future<ProductPage> getProducts({required int limit, required int skip});

  /// One page of products in the category [slug] (GET /products/category/{slug}).
  Future<ProductPage> getProductsByCategory({
    required String slug,
    required int limit,
    required int skip,
  });

  /// One page of products matching [query] (GET /products/search?q=).
  Future<ProductPage> searchProducts({
    required String query,
    required int limit,
    required int skip,
  });

  /// One product with its reviews, for Product detail (GET /products/{id}).
  Future<Product> getProduct(int id);

  /// All categories for the Home chips (GET /products/categories).
  Future<List<Category>> getCategories();
}
