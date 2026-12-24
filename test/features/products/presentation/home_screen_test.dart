import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shoplite/core/errors/failure.dart';
import 'package:shoplite/core/network/connectivity_provider.dart';
import 'package:shoplite/core/theme/app_theme.dart';
import 'package:shoplite/features/auth/data/providers/auth_providers.dart';
import 'package:shoplite/features/auth/domain/entities/user.dart';
import 'package:shoplite/features/auth/domain/repositories/auth_repository.dart';
import 'package:shoplite/features/products/data/providers/product_providers.dart';
import 'package:shoplite/features/products/domain/entities/category.dart';
import 'package:shoplite/features/products/domain/entities/product_page.dart';
import 'package:shoplite/features/products/domain/repositories/product_repository.dart';
import 'package:shoplite/features/products/presentation/home_screen.dart';
import 'package:shoplite/features/products/presentation/widgets/home_header.dart';
import 'package:shoplite/features/products/presentation/widgets/home_skeleton.dart';
import 'package:shoplite/features/products/presentation/widgets/product_card.dart';

import '../product_fixtures.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late MockAuthRepository auth;
  late MockProductRepository repository;

  // Empty image: no avatar request in tests.
  const user = User(
    id: 1,
    username: 'emilys',
    email: 'emily.johnson@x.dummyjson.com',
    firstName: 'Emily',
    lastName: 'Johnson',
    image: '',
  );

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
  Future<ProductPage> beautyPage() =>
      repository.getProductsByCategory(slug: 'beauty', limit: 20, skip: 0);
  Future<ProductPage> phonesPage() =>
      repository.getProductsByCategory(slug: 'smartphones', limit: 20, skip: 0);

  setUp(() {
    auth = MockAuthRepository();
    repository = MockProductRepository();
    when(auth.getCurrentUser).thenAnswer((_) async => user);
    when(firstPage).thenAnswer((_) async => buildPage(count: 20, total: 30));
    when(secondPage).thenAnswer((_) async => buildPage(count: 10, total: 30));
    when(beautyPage).thenAnswer((_) async => buildPage(count: 1, total: 1));
    when(phonesPage).thenAnswer((_) async => buildPage(count: 2, total: 2));
    when(
      () => repository.getProductsByCategory(
        slug: 'smartphones',
        limit: 100,
        skip: 0,
      ),
    ).thenAnswer((_) async => buildPage(count: 2, total: 2));
    when(repository.getCategories).thenAnswer(
      (_) async => const [
        Category(slug: 'beauty', name: 'Beauty'),
        Category(slug: 'smartphones', name: 'Smartphones'),
      ],
    );
  });

  Future<void> pumpHome(
    WidgetTester tester, {
    bool isOffline = false,
    double textScale = 1,
  }) async {
    // The design frame.
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          productRepositoryProvider.overrideWithValue(repository),
          isOfflineProvider.overrideWith((ref) => Stream.value(isOffline)),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  // Two pumps: one for the request, one for the rebuild.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('shows the user, categories, promo and products', (tester) async {
    await pumpHome(tester);

    expect(find.text('Hi, Emily'), findsOneWidget);
    expect(find.text('Beauty'), findsOneWidget);
    expect(find.text('UP TO 10% OFF'), findsOneWidget);
    expect(find.text('30 items'), findsOneWidget);
    // 9.99 with 10.48% off.
    expect(find.text(r'$8.94'), findsWidgets);
  });

  testWidgets('shows the skeleton while page 1 loads', (tester) async {
    when(firstPage).thenAnswer((_) => Completer<ProductPage>().future);

    await pumpHome(tester);

    expect(find.byType(HomeSkeleton), findsOneWidget);
  });

  testWidgets('a failed page 1 shows Retry, which loads again', (tester) async {
    when(firstPage).thenAnswer((_) async => throw const NetworkFailure());
    await pumpHome(tester);
    expect(find.text('Something went wrong'), findsOneWidget);

    when(firstPage).thenAnswer((_) async => buildPage(count: 2, total: 2));
    await tester.tap(find.text('Retry'));
    await settle(tester);

    expect(find.byType(ProductCard), findsWidgets);
  });

  testWidgets('scrolling near the end loads page 2 once', (tester) async {
    await pumpHome(tester);
    verifyNever(secondPage);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
    await settle(tester);

    verify(secondPage).called(1);
  });

  testWidgets('a failed page 2 waits for Retry', (tester) async {
    when(secondPage).thenAnswer((_) async => throw const NetworkFailure());
    await pumpHome(tester);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -5000));
    await settle(tester);
    // Scrolling again must not send the request again.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 50));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await settle(tester);
    verify(secondPage).called(1);

    await tester.tap(find.text('Retry'));
    await settle(tester);
    verify(secondPage).called(1);
  });

  testWidgets('a chip loads its category', (tester) async {
    await pumpHome(tester);

    await tester.tap(find.text('Beauty'));
    await settle(tester);

    expect(find.text('1 item'), findsOneWidget);
    expect(find.byType(ProductCard), findsOneWidget);
  });

  testWidgets('a failed category keeps the chips and shows Retry', (
    tester,
  ) async {
    when(beautyPage).thenAnswer((_) async => throw const NetworkFailure());
    await pumpHome(tester);

    await tester.tap(find.text('Beauty'));
    await settle(tester);

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Beauty'), findsOneWidget);
    expect(find.byType(ProductCard), findsNothing);
    // Page 2 must not be added to the old category's products.
    verifyNever(
      () =>
          repository.getProductsByCategory(slug: 'beauty', limit: 20, skip: 20),
    );
  });

  testWidgets('Explore selects the promo category', (tester) async {
    await pumpHome(tester);

    await tester.tap(find.text('Explore'));
    await settle(tester);

    verify(phonesPage).called(1);
    expect(find.text('2 items'), findsOneWidget);
  });

  testWidgets('shows the offline banner', (tester) async {
    await pumpHome(tester, isOffline: true);

    expect(
      find.text("You're offline. Showing saved products."),
      findsOneWidget,
    );
  });

  testWidgets('large text does not overflow', (tester) async {
    // An overflow is an exception, which fails the test.
    await pumpHome(tester, textScale: 2);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await settle(tester);

    expect(find.byType(ProductCard), findsWidgets);
  });

  test('greetingFor changes at 12 and 18', () {
    expect(greetingFor(11), 'Good morning');
    expect(greetingFor(12), 'Good afternoon');
    expect(greetingFor(17), 'Good afternoon');
    expect(greetingFor(18), 'Good evening');
  });
}
