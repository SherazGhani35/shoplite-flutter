import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shoplite/core/errors/failure.dart';
import 'package:shoplite/core/router/app_router.dart';
import 'package:shoplite/core/router/route_paths.dart';
import 'package:shoplite/features/auth/data/providers/auth_providers.dart';
import 'package:shoplite/features/auth/domain/entities/user.dart';
import 'package:shoplite/features/auth/domain/repositories/auth_repository.dart';
import 'package:shoplite/features/auth/presentation/providers/session_notifier.dart';
import 'package:shoplite/main.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late ProviderContainer container;

  const user = User(
    id: 1,
    username: 'emilys',
    email: 'emily.johnson@x.dummyjson.com',
    firstName: 'Emily',
    lastName: 'Johnson',
    image: 'https://dummyjson.com/icon/emilys/128',
  );

  setUp(() {
    repository = MockAuthRepository();
    container = ProviderContainer.test(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
      retry: (_, _) => null,
    );
  });

  // Starts the real app with our container, so the real router runs.
  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const ShopLiteApp(),
      ),
    );
  }

  // The path the router is showing right now, e.g. '/login'.
  String currentPath() => container
      .read(routerProvider)
      .routerDelegate
      .currentConfiguration
      .uri
      .path;

  testWidgets('stays on Splash while the session is loading', (tester) async {
    // A Future that never completes: the session stays in AsyncLoading.
    when(repository.getCurrentUser)
        .thenAnswer((_) => Completer<User?>().future);

    await pumpApp(tester);
    // pump, not pumpAndSettle: the spinner never stops animating.
    await tester.pump();

    expect(currentPath(), RoutePaths.splash);
  });

  testWidgets('stays on Splash with Retry when the session fails', (
    tester,
  ) async {
    when(repository.getCurrentUser).thenThrow(const NetworkFailure());

    await pumpApp(tester);
    await tester.pumpAndSettle();

    expect(currentPath(), RoutePaths.splash);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('goes to Login when no one is logged in', (tester) async {
    when(repository.getCurrentUser).thenAnswer((_) async => null);

    await pumpApp(tester);
    await tester.pumpAndSettle();

    expect(currentPath(), RoutePaths.login);
  });

  testWidgets('goes to Home when a user is logged in', (tester) async {
    when(repository.getCurrentUser).thenAnswer((_) async => user);

    await pumpApp(tester);
    await tester.pumpAndSettle();

    expect(currentPath(), RoutePaths.home);
  });

  testWidgets('moves from Login to Home after login', (tester) async {
    when(repository.getCurrentUser).thenAnswer((_) async => null);
    await pumpApp(tester);
    await tester.pumpAndSettle();

    // What LoginNotifier does after a successful login.
    container.read(sessionNotifierProvider.notifier).setUser(user);
    await tester.pumpAndSettle();

    expect(currentPath(), RoutePaths.home);
  });

  testWidgets('moves from Home to Login after logout', (tester) async {
    when(repository.getCurrentUser).thenAnswer((_) async => user);
    when(repository.logout).thenAnswer((_) async {});
    await pumpApp(tester);
    await tester.pumpAndSettle();

    await container.read(sessionNotifierProvider.notifier).logout();
    await tester.pumpAndSettle();

    expect(currentPath(), RoutePaths.login);
  });
}
