import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shoplite/core/errors/failure.dart';
import 'package:shoplite/features/auth/data/providers/auth_providers.dart';
import 'package:shoplite/features/auth/domain/entities/user.dart';
import 'package:shoplite/features/auth/domain/repositories/auth_repository.dart';
import 'package:shoplite/features/auth/presentation/providers/login_notifier.dart';
import 'package:shoplite/features/auth/presentation/providers/session_notifier.dart';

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

  // Matches a login call with any username and password.
  Future<User> anyLogin() => repository.login(
    username: any(named: 'username'),
    password: any(named: 'password'),
  );

  // Shortcuts: the current state, and a login with valid input.
  AsyncValue<User?> readState() => container.read(loginNotifierProvider);
  Future<void> login() => container
      .read(loginNotifierProvider.notifier)
      .login(username: 'emilys', password: 'emilyspass');

  // What the app-wide session holds.
  AsyncValue<User?> readSession() => container.read(sessionNotifierProvider);

  setUp(() {
    repository = MockAuthRepository();

    // login() reads the session, which runs its build(). Start every test
    // logged out, so build() doesn't call an unstubbed mock method.
    when(repository.getCurrentUser).thenAnswer((_) async => null);

    // A ProviderScope without widgets. The override swaps the real
    // repository for the mock. It disposes itself after each test.
    container = ProviderContainer.test(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
    );

    // Acts like the open screen: without a listener, autoDispose would
    // throw the notifier away in the middle of a test.
    container.listen(loginNotifierProvider, (_, _) {});
  });

  group('LoginNotifier', () {
    test('starts with no user and is not loading', () {
      expect(readState().isLoading, isFalse);
      expect(readState().value, isNull);
    });

    test('is loading during the request, then holds the user', () async {
      when(anyLogin).thenAnswer((_) async => user);

      // No await yet, so we can look at the state in the middle.
      final request = login();
      expect(readState().isLoading, isTrue);

      await request;
      expect(readState().isLoading, isFalse);
      expect(readState().value, user);
    });

    test('holds the Failure when login fails', () async {
      when(anyLogin).thenThrow(const ServerFailure('Invalid credentials'));

      await login();

      expect(readState().isLoading, isFalse);
      expect(
        readState().error,
        isA<ServerFailure>().having(
          (f) => f.message,
          'message',
          'Invalid credentials',
        ),
      );
    });

    test('ignores a second login while the first is running', () async {
      when(anyLogin).thenAnswer((_) async => user);

      // Two quick taps on the button.
      await Future.wait([login(), login()]);

      verify(anyLogin).called(1);
    });

    test('gives the user to the session after a successful login', () async {
      when(anyLogin).thenAnswer((_) async => user);
      // Let the session finish its start-up check (logged out).
      await container.read(sessionNotifierProvider.future);

      await login();

      expect(readSession().value, user);
    });

    test('leaves the session logged out when login fails', () async {
      when(anyLogin).thenThrow(const ServerFailure('Invalid credentials'));
      await container.read(sessionNotifierProvider.future);

      await login();

      expect(readSession().value, isNull);
    });
  });
}
