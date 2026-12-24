import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shoplite/core/errors/failure.dart';
import 'package:shoplite/features/products/data/providers/product_providers.dart';
import 'package:shoplite/features/products/domain/entities/category.dart';
import 'package:shoplite/features/products/domain/repositories/product_repository.dart';
import 'package:shoplite/features/products/presentation/providers/category_providers.dart';

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  group('categoriesProvider', () {
    late MockProductRepository repository;
    late ProviderContainer container;

    setUp(() {
      repository = MockProductRepository();
      container = ProviderContainer.test(
        overrides: [productRepositoryProvider.overrideWithValue(repository)],
      );
    });

    test('loads categories from the repository', () async {
      const categories = [Category(slug: 'beauty', name: 'Beauty')];
      when(repository.getCategories).thenAnswer((_) async => categories);

      expect(await container.read(categoriesProvider.future), categories);
    });

    // testWidgets has a fake clock, so pump(10s) does not really wait.
    testWidgets('a failure is exposed and not retried', (tester) async {
      when(repository.getCategories)
          .thenAnswer((_) async => throw const NetworkFailure());
      container.listen(categoriesProvider, (_, _) {});

      await tester.pump(const Duration(seconds: 10));

      final state = container.read(categoriesProvider);
      expect(state, isA<AsyncError<List<Category>>>());
      expect(state.error, isA<NetworkFailure>());
      verify(repository.getCategories).called(1);
    });
  });

  group('selectedCategoryProvider', () {
    late ProviderContainer container;
    late ProviderSubscription<String?> subscription;

    String? selected() => container.read(selectedCategoryProvider);
    void select(String? slug) =>
        container.read(selectedCategoryProvider.notifier).select(slug);

    setUp(() {
      container = ProviderContainer.test();
      // Acts like the screen: keeps the autoDispose provider alive.
      subscription = container.listen(selectedCategoryProvider, (_, _) {});
    });

    test('starts on All (null)', () {
      expect(selected(), isNull);
    });

    test('select changes the category, and null goes back to All', () {
      select('beauty');
      expect(selected(), 'beauty');

      select(null);
      expect(selected(), isNull);
    });

    test('resets to All after the last listener is removed', () async {
      select('beauty');

      subscription.close();
      await container.pump(); // Lets Riverpod run autoDispose.

      expect(selected(), isNull);
    });
  });
}
