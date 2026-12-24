import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shoplite/core/errors/failure.dart';
import 'package:shoplite/features/products/data/providers/product_providers.dart';
import 'package:shoplite/features/products/domain/entities/product_page.dart';
import 'package:shoplite/features/products/domain/repositories/product_repository.dart';
import 'package:shoplite/features/products/presentation/providers/category_providers.dart';
import 'package:shoplite/features/products/presentation/providers/home_products_notifier.dart';
import 'package:shoplite/features/products/presentation/providers/home_products_state.dart';

import '../../product_fixtures.dart';

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late MockProductRepository repository;
  late ProviderContainer container;

  // A page with [count] products.
  ProductPage buildPage({required int count, required int total}) {
    return ProductPage(
      products: List.generate(count, (_) => buildProduct()),
      total: total,
      skip: 0,
      limit: 20,
    );
  }

  Future<ProductPage> firstPage() => repository.getProducts(limit: 20, skip: 0);
  Future<ProductPage> secondPage() =>
      repository.getProducts(limit: 20, skip: 20);

  Future<HomeProductsState> waitForBuild() =>
      container.read(homeProductsProvider.future);
  HomeProductsState readData() =>
      container.read(homeProductsProvider).requireValue;
  HomeProductsNotifier notifier() =>
      container.read(homeProductsProvider.notifier);

  setUp(() {
    repository = MockProductRepository();
    container = ProviderContainer.test(
      overrides: [productRepositoryProvider.overrideWithValue(repository)],
    );
    when(firstPage).thenAnswer((_) async => buildPage(count: 20, total: 30));
    // Acts like the screen: without a listener, autoDispose clears the state.
    container.listen(homeProductsProvider, (_, _) {});
  });

  test('build loads page 1', () async {
    final data = await waitForBuild();

    expect(data.products, hasLength(20));
    expect(data.total, 30);
    expect(data.hasMore, isTrue);
  });

  test('loadMore adds page 2 and then stops', () async {
    when(secondPage).thenAnswer((_) async => buildPage(count: 10, total: 30));
    await waitForBuild();

    await notifier().loadMore();
    await notifier().loadMore();

    expect(readData().products, hasLength(30));
    expect(readData().hasMore, isFalse);
    verify(secondPage).called(1);
  });

  test('two quick loadMore calls send one request', () async {
    when(secondPage).thenAnswer((_) async => buildPage(count: 20, total: 60));
    await waitForBuild();

    await Future.wait([notifier().loadMore(), notifier().loadMore()]);

    expect(readData().products, hasLength(40));
    verify(secondPage).called(1);
  });

  test('a failed page keeps the products, and retry works', () async {
    when(secondPage).thenAnswer((_) async => throw const NetworkFailure());
    await waitForBuild();

    await notifier().loadMore();

    expect(readData().products, hasLength(20));
    expect(readData().isLoadingMore, isFalse);
    expect(readData().loadMoreFailure, isA<NetworkFailure>());

    when(secondPage).thenAnswer((_) async => buildPage(count: 10, total: 30));
    await notifier().loadMore();

    expect(readData().products, hasLength(30));
    expect(readData().loadMoreFailure, isNull);
  });

  test('changing category drops the old page', () async {
    // A Completer lets the test decide when the request finishes.
    final oldPage = Completer<ProductPage>();
    when(secondPage).thenAnswer((_) => oldPage.future);
    when(
      () =>
          repository.getProductsByCategory(slug: 'beauty', limit: 20, skip: 0),
    ).thenAnswer((_) async => buildPage(count: 5, total: 5));
    await waitForBuild();

    final loadMore = notifier().loadMore();
    container.read(selectedCategoryProvider.notifier).select('beauty');
    await waitForBuild();
    oldPage.complete(buildPage(count: 10, total: 30));
    await loadMore;

    expect(readData().products, hasLength(5));
  });
}
