import 'package:dio/dio.dart';
import 'package:shoplite/core/errors/failure.dart';
import 'package:shoplite/core/network/dio_error_mapper.dart';
import 'package:shoplite/features/products/data/datasources/product_remote_data_source.dart';
import 'package:shoplite/features/products/domain/entities/category.dart';
import 'package:shoplite/features/products/domain/entities/product.dart';
import 'package:shoplite/features/products/domain/entities/product_page.dart';
import 'package:shoplite/features/products/domain/repositories/product_repository.dart';

/// Real ProductRepository: API through the remote source.
/// Every error leaves this class as a Failure.
class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl(this._remote);

  final ProductRemoteDataSource _remote;

  @override
  Future<ProductPage> getProducts({required int limit, required int skip}) {
    return _guard(() async {
      final dto = await _remote.getProducts(limit: limit, skip: skip);
      return dto.toEntity();
    });
  }

  @override
  Future<ProductPage> getProductsByCategory({
    required String slug,
    required int limit,
    required int skip,
  }) {
    return _guard(() async {
      final dto = await _remote.getProductsByCategory(
        slug: slug,
        limit: limit,
        skip: skip,
      );
      return dto.toEntity();
    });
  }

  @override
  Future<ProductPage> searchProducts({
    required String query,
    required int limit,
    required int skip,
  }) {
    return _guard(() async {
      final dto = await _remote.searchProducts(
        query: query,
        limit: limit,
        skip: skip,
      );
      return dto.toEntity();
    });
  }

  @override
  Future<Product> getProduct(int id) {
    return _guard(() async {
      final dto = await _remote.getProduct(id);
      return dto.toEntity();
    });
  }

  @override
  Future<List<Category>> getCategories() {
    return _guard(() async {
      final dtos = await _remote.getCategories();
      return dtos.map((dto) => dto.toEntity()).toList();
    });
  }

  // Runs one request and turns any error into a Failure.
  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      // `await` is needed: without it, errors skip this try/catch.
      return await request();
    } on DioException catch (e) {
      // Network or API error: Network / Server / Unknown failure.
      throw e.toFailure();
    } catch (_) {
      // Anything else: bad JSON, a null body.
      throw const UnknownFailure();
    }
  }
}
