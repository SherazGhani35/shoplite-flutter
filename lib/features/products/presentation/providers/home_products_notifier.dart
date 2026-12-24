import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shoplite/core/errors/failure.dart';
import 'package:shoplite/features/products/data/providers/product_providers.dart';
import 'package:shoplite/features/products/domain/entities/product_page.dart';
import 'package:shoplite/features/products/presentation/providers/category_providers.dart';
import 'package:shoplite/features/products/presentation/providers/home_products_state.dart';

//Loads the Home products grid page by page.
class HomeProductsNotifier extends AsyncNotifier<HomeProductsState> {
  static const _pageSize = 20;

  // 1. Runs when Home opens, and again when the category changes.
  @override
  Future<HomeProductsState> build() async {
    final slug = ref.watch(selectedCategoryProvider);
    final page = await _fetchPage(slug: slug, skip: 0);
    return HomeProductsState(products: page.products, total: page.total);
  }

  /// Loads the next page and adds it to the list. Also used by Retry.
  Future<void> loadMore() async {
    //2. Stop if page 1 is not ready , a page is loading, or none are left
    final current = state.value;
    if (current == null || state.isLoading || state.hasError) return;
    if (current.isLoadingMore || !current.hasMore) return;

    //3. Keep the products and show the bottom spinner.
    final loading = current.copyWith(
      isLoadingMore: true,
      loadMoreFailure: null,
    );
    state = AsyncData(loading);

    HomeProductsState next;
    try {
      //4. Skip the products we already have.
      final page = await _fetchPage(
        slug: ref.read(selectedCategoryProvider),
        skip: current.products.length,
      );

      //5. Old Products + new products..
      next = HomeProductsState(
        products: [...current.products, ...page.products],
        total: page.total,
      );
    } on Failure catch (failure) {
      //6. Keep the old products and show Retry.
      next = current.copyWith(loadMoreFailure: failure);
    }

    //07 Drop the result if Home closed or the category changed
    if (!ref.mounted) return;
    if (state.isLoading || !identical(state.value, loading)) return;

    //08. Save it: the screen rebuilds.
    state = AsyncData(next);
  }

  //Picks the right request : all products or one category.
  Future<ProductPage> _fetchPage({required String? slug, required int skip}) {
    final repository = ref.read(productRepositoryProvider);
    if (slug == null) {
      return repository.getProducts(limit: _pageSize, skip: skip);
    }
    return repository.getProductsByCategory(
      slug: slug,
      limit: _pageSize,
      skip: skip,
    );
  }
}

final homeProductsProvider =
    AsyncNotifierProvider.autoDispose<HomeProductsNotifier, HomeProductsState>(
      HomeProductsNotifier.new,
      retry: (retryCount, error) => null,
    );
