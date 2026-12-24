import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shoplite/features/products/data/providers/product_providers.dart';
import 'package:shoplite/features/products/domain/entities/category.dart';

//All Categories for the Home chips.
final categoriesProvider = FutureProvider<List<Category>>(
  (ref) => ref.watch(productRepositoryProvider).getCategories(),
  retry: (retryCount, error) => null,
);

//The Selected category slug. null = the "All" chip.
class SelectedCategoryNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? slug) => state = slug;
}

//autoDispose: Home Starts on "All" again after a new login.
final selectedCategoryProvider =
    NotifierProvider.autoDispose<SelectedCategoryNotifier, String?>(
      SelectedCategoryNotifier.new,
    );
