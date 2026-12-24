import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shoplite/core/errors/failure.dart';
import 'package:shoplite/features/products/data/datasources/product_remote_data_source.dart';
import 'package:shoplite/features/products/data/models/category_dto.dart';
import 'package:shoplite/features/products/data/models/product_page_dto.dart';
import 'package:shoplite/features/products/data/repositories/product_repository_impl.dart';

class MockProductRemoteDataSource extends Mock
    implements ProductRemoteDataSource {}

void main() {
  late MockProductRemoteDataSource remote;
  late ProductRepositoryImpl repository;

  // New objects before every test, so tests can't affect each other.
  setUp(() {
    remote = MockProductRemoteDataSource();
    repository = ProductRepositoryImpl(remote);
  });

  // Makes the fake data source fail with [error].
  void stubProductsError(Object error) {
    when(
      () => remote.getProducts(
        limit: any(named: 'limit'),
        skip: any(named: 'skip'),
      ),
    ).thenAnswer((_) async => throw error);
  }

  group('success', () {
    test('getProducts passes limit and skip, and returns the page', () async {
      when(() => remote.getProducts(limit: 20, skip: 40)).thenAnswer(
        (_) async =>
            const ProductPageDto(products: [], total: 194, skip: 40, limit: 20),
      );

      final page = await repository.getProducts(limit: 20, skip: 40);

      expect(page.total, 194);
      expect(page.skip, 40);
      verify(() => remote.getProducts(limit: 20, skip: 40)).called(1);
    });

    test('getCategories maps every DTO to an entity', () async {
      when(() => remote.getCategories()).thenAnswer(
        (_) async => const [CategoryDto(slug: 'beauty', name: 'Beauty')],
      );

      final categories = await repository.getCategories();

      expect(categories.single.slug, 'beauty');
      expect(categories.single.name, 'Beauty');
    });
  });

  group('errors become Failures', () {
    final request = RequestOptions(path: '/products');

    test('no connection -> NetworkFailure', () async {
      stubProductsError(
        DioException(
          requestOptions: request,
          type: DioExceptionType.connectionError,
        ),
      );

      await expectLater(
        repository.getProducts(limit: 20, skip: 0),
        throwsA(isA<NetworkFailure>()),
      );
    });

    test('error status -> ServerFailure with the API message', () async {
      stubProductsError(
        DioException(
          requestOptions: request,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: request,
            statusCode: 500,
            data: {'message': 'Server is down'},
          ),
        ),
      );

      await expectLater(
        repository.getProducts(limit: 20, skip: 0),
        throwsA(
          isA<ServerFailure>().having(
            (failure) => failure.message,
            'message',
            'Server is down',
          ),
        ),
      );
    });

    test('bad JSON -> UnknownFailure', () async {
      stubProductsError(const FormatException('bad JSON'));

      await expectLater(
        repository.getProducts(limit: 20, skip: 0),
        throwsA(isA<UnknownFailure>()),
      );
    });
  });
}
