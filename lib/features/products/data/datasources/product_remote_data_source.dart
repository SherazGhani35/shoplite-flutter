import 'package:dio/dio.dart';
import 'package:shoplite/core/network/api_endpoints.dart';
import 'package:shoplite/features/products/data/models/category_dto.dart';
import 'package:shoplite/features/products/data/models/product_dto.dart';
import 'package:shoplite/features/products/data/models/product_page_dto.dart';

/// Talks to the DummyJSON product endpoints.
///
/// It only sends requests and parses JSON. It does not catch errors:
/// a DioException goes up to the repository, which turns it into a Failure.
class ProductRemoteDataSource {
  const ProductRemoteDataSource(this._dio);

  final Dio _dio;

  /// GET /products?limit=&skip=
  Future<ProductPageDto> getProducts({required int limit, required int skip}) {
    return _getPage(ApiEndpoints.products, {'limit': limit, 'skip': skip});
  }

  /// GET /products/category/{slug}?limit=&skip=
  Future<ProductPageDto> getProductsByCategory({
    required String slug,
    required int limit,
    required int skip,
  }) {
    return _getPage(ApiEndpoints.productsByCategory(slug), {
      'limit': limit,
      'skip': skip,
    });
  }

  /// GET /products/search?q=&limit=&skip=
  Future<ProductPageDto> searchProducts({
    required String query,
    required int limit,
    required int skip,
  }) {
    return _getPage(ApiEndpoints.productSearch, {
      'q': query,
      'limit': limit,
      'skip': skip,
    });
  }

  /// GET /products/{id}
  Future<ProductDto> getProduct(int id) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.productById(id),
    );
    return ProductDto.fromJson(response.data!);
  }

  /// GET /products/categories (the body is a JSON list, not a map).
  Future<List<CategoryDto>> getCategories() async {
    final response = await _dio.get<List<dynamic>>(
      ApiEndpoints.productCategories,
    );
    return response.data!
        .map((json) => CategoryDto.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  // The three list endpoints share one response shape, so one helper parses them.
  Future<ProductPageDto> _getPage(
    String path,
    Map<String, dynamic> queryParameters,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: queryParameters,
    );
    return ProductPageDto.fromJson(response.data!);
  }
}
