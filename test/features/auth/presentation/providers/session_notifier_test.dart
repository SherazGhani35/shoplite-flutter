import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shoplite/core/errors/failure.dart';
import 'package:shoplite/features/auth/data/providers/auth_providers.dart';
import 'package:shoplite/features/auth/domain/entities/user.dart';
import 'package:shoplite/features/auth/domain/repositories/auth_repository.dart';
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

  // Shortcuts: the current state, the notifier, and "wait for build()".
  AsyncValue<User?> readState() => container.read(sessionNotifierProvider);
  SessionNotifier notifier() =>
      container.read(sessionNotifierProvider.notifier);
  Future<User?> waitForBuild() =>
      container.read(sessionNotifierProvider.future);

  setUp(() {
    repository = MockAuthRepository();
    container = ProviderContainer.test(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
      // Riverpod 3 retries a failed provider by itself. Turn that off, so
      // each test controls exactly how many times build() runs.
      retry: (_, _) => null,
    );
  });

  group('SessionNotifier build', () {
    test('is loading while the saved token is checked', () {
      when(repository.getCurrentUser).thenAnswer((_) async => user);

      expect(readState().isLoading, isTrue);
    });

    test('holds the user when a valid token is saved', () async {
      when(repository.getCurrentUser).thenAnswer((_) async => user);

      await waitForBuild();

      expect(readState().value, user);
    });

    test('holds null when no one is logged in', () async {
      when(repository.getCurrentUser).thenAnswer((_) async => null);

      await waitForBuild();

      expect(readState().hasValue, isTrue);
      expect(readState().value, isNull);
    });

    test('holds the Failure when the user cannot be loaded', () async {
      when(repository.getCurrentUser).thenThrow(const NetworkFailure());

      // .future fails with the same error that build() threw.
      await expectLater(waitForBuild(), throwsA(isA<NetworkFailure>()));

      expect(readState().error, isA<NetworkFailure>());
    });
  });

  group('SessionNotifier actions', () {
    test('setUser stores the user from login', () async {
      when(repository.getCurrentUser).thenAnswer((_) async => null);
      await waitForBuild();

      notifier().setUser(user);

      expect(readState().value, user);
    });

    test('logout deletes the tokens and clears the user', () async {
      when(repository.getCurrentUser).thenAnswer((_) async => user);
      when(repository.logout).thenAnswer((_) async {});
      await waitForBuild();

      await notifier().logout();

      verify(repository.logout).called(1);
      expect(readState().value, isNull);
    });

    test('logout keeps the user when deleting the tokens fails', () async {
      when(repository.getCurrentUser).thenAnswer((_) async => user);
      when(repository.logout).thenThrow(const UnknownFailure());
      await waitForBuild();

      await expectLater(notifier().logout(), throwsA(isA<UnknownFailure>()));

      // The tokens are still saved, so the user must stay logged in.
      expect(readState().value, user);
    });

    test('retry loads the user again after an error', () async {
      // First call fails (no internet), second call works.
      var calls = 0;
      when(repository.getCurrentUser).thenAnswer((_) async {
        calls++;
        if (calls == 1) throw const NetworkFailure();
        return user;
      });
      await expectLater(waitForBuild(), throwsA(isA<NetworkFailure>()));

      notifier().retry();
      await waitForBuild();

      expect(calls, 2);
      expect(readState().value, user);
    });
  });
}
