import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shoplite/core/errors/failure.dart';
import 'package:shoplite/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:shoplite/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:shoplite/features/auth/data/models/login_response_dto.dart';
import 'package:shoplite/features/auth/data/models/user_dto.dart';
import 'package:shoplite/features/auth/data/repositories/auth_repository_impl.dart';

// Fake versions of the data sources. `implements` keeps the method
// signatures, and `Mock` lets each test choose what they return.

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}

void main() {
  late MockAuthRemoteDataSource remote;
  late MockAuthLocalDataSource local;
  late AuthRepositoryImpl repository;

  // A valid response the remote source "returns".
  const dto = LoginResponseDto(
    id: 1,
    username: 'emilys',
    email: 'emily.johnson@x.dummyjs',
    firstName: 'Emily',
    lastName: 'Johnson',
    image: 'https://dummyjson.com/icon/emilys/128',
    accessToken: 'access-token',
    refreshToken: 'refresh-token',
  );

  // The user GET /auth/me "returns".
  const userDto = UserDto(
    id: 1,
    username: 'emilys',
    email: 'emily.johnson@x.dummyjson.com',
    firstName: 'Emily',
    lastName: 'Johnson',
    image: 'https://dummyjson.com/icon/emilys/128',
  );

  // A dio error with the given HTTP status, like the API sends.
  DioException badResponse(int statusCode) {
    final requestOptions = RequestOptions(path: '/auth/me');
    return DioException(
      requestOptions: requestOptions,
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: requestOptions,
        statusCode: statusCode,
      ),
    );
  }

  //Short helpers , so each test reads like a sentence.\
  void stubLoginSuccess() {
    when(
      () => remote.login(
        username: any(named: 'username'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => dto);
  }

  void stubLoginThrows(Object error) {
    when(
      () => remote.login(
        username: any(named: 'username'),
        password: any(named: 'password'),
      ),
    ).thenThrow(error);
  }

  void stubSaveTokensSuccess() {
    when(
      () => local.saveTokens(
        accessToken: any(named: 'accessToken'),
        refreshToken: any(named: 'refreshToken'),
      ),
    ).thenAnswer((_) async {});
  }

  // Fresh mocks before every test, so one test can't affect another.
  setUp(() {
    remote = MockAuthRemoteDataSource();
    local = MockAuthLocalDataSource();
    repository = AuthRepositoryImpl(remote: remote, local: local);
  });

  group('AuthRepositoryImpl.login', () {
    test('returns the User and saves both tokens', () async {
      // Arrange: remote returns the dto, storage saves without error.
      stubLoginSuccess();
      stubSaveTokensSuccess();

      // Act: call the method we are testing.
      final user = await repository.login(
        username: 'emilys',
        password: 'emilyspass',
      );

      // Assert: the result is correct...
      expect(user.id, 1);
      expect(user.username, 'emilys');

      // ...and the side effect happened: the exact tokens were saved, once.
      verify(
        () => local.saveTokens(
          accessToken: 'access-token',
          refreshToken: 'refresh-token',
        ),
      ).called(1);
    });

    test('throws ServerFailure with the API message on a 400', () async {
      // Arrange: remote throws the same error dio gives for wrong credentials.
      final requestOptions = RequestOptions(path: '/auth/login');
      stubLoginThrows(
        DioException(
          requestOptions: requestOptions,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: requestOptions,
            statusCode: 400,
            data: {'message': 'Invalid credentials'},
          ),
        ),
      );

      // Act + Assert together: the Future must throw, so we pass it
      // straight into expectLater instead of awaiting it first.
      await expectLater(
        repository.login(username: 'emilys', password: 'wrong'),
        throwsA(
          isA<ServerFailure>().having(
            (p0) => p0.message,
            'message',
            'Invalid credentials',
          ),
        ),
      );

      // Assert: a failed login saved nothing.
      verifyNever(
        () => local.saveTokens(
          accessToken: any(named: 'accessToken'),
          refreshToken: any(named: 'refreshToken'),
        ),
      );
    });

    test('throws NetworkFailure when there is no connection', () async {
      // Arrange: remote fails like a phone with no internet.
      stubLoginThrows(
        DioException(
          requestOptions: RequestOptions(path: '/auth/login'),
          type: DioExceptionType.connectionError,
        ),
      );

      // Act + Assert
      await expectLater(
        repository.login(username: 'emilys', password: 'emilyspass'),
        throwsA(isA<NetworkFailure>()),
      );
    });

    test('throws UnknownFailure when saving the tokens fails', () async {
      // Arrange: login works, but storage throws (not a DioException).
      stubLoginSuccess();
      when(
        () => local.saveTokens(
          accessToken: any(named: 'accessToken'),
          refreshToken: any(named: 'refreshToken'),
        ),
      ).thenThrow(Exception('storage error'));

      // Act + Assert: the catch-all in the repository turns it into UnknownFailure.
      await expectLater(
        repository.login(username: 'emilys', password: 'emilyspass'),
        throwsA(isA<UnknownFailure>()),
      );
    });
  });

  group('AuthRepositoryImpl.getCurrentUser', () {
    test('returns null without a request when no token is saved', () async {
      when(local.getAccessToken).thenAnswer((_) async => null);

      expect(await repository.getCurrentUser(), isNull);

      // No token means no one is logged in, so the API isn't called.
      verifyNever(remote.getMe);
    });

    test('returns the User from /auth/me when a token is saved', () async {
      when(local.getAccessToken).thenAnswer((_) async => 'access-token');
      when(remote.getMe).thenAnswer((_) async => userDto);

      final user = await repository.getCurrentUser();

      expect(user?.id, 1);
      expect(user?.username, 'emilys');
    });

    test('deletes the tokens and returns null on a 401', () async {
      when(local.getAccessToken).thenAnswer((_) async => 'expired-token');
      when(remote.getMe).thenThrow(badResponse(401));
      when(local.clearTokens).thenAnswer((_) async {});

      expect(await repository.getCurrentUser(), isNull);

      // The bad token is gone, so the next app start shows Login.
      verify(local.clearTokens).called(1);
    });

    test('returns null on a 401 even when deleting the tokens fails', () async {
      when(local.getAccessToken).thenAnswer((_) async => 'expired-token');
      when(remote.getMe).thenThrow(badResponse(401));
      when(local.clearTokens).thenThrow(Exception('storage error'));

      expect(await repository.getCurrentUser(), isNull);
    });

    test('throws NetworkFailure and keeps the tokens when offline', () async {
      when(local.getAccessToken).thenAnswer((_) async => 'access-token');
      when(remote.getMe).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/auth/me'),
          type: DioExceptionType.connectionError,
        ),
      );

      await expectLater(
        repository.getCurrentUser(),
        throwsA(isA<NetworkFailure>()),
      );

      // No internet doesn't mean the token is bad: keep it for Retry.
      verifyNever(local.clearTokens);
    });

    test('throws ServerFailure and keeps the tokens on a 500', () async {
      when(local.getAccessToken).thenAnswer((_) async => 'access-token');
      when(remote.getMe).thenThrow(badResponse(500));

      await expectLater(
        repository.getCurrentUser(),
        throwsA(isA<ServerFailure>()),
      );
      verifyNever(local.clearTokens);
    });

    test('throws UnknownFailure when reading the token fails', () async {
      when(local.getAccessToken).thenThrow(Exception('storage error'));

      await expectLater(
        repository.getCurrentUser(),
        throwsA(isA<UnknownFailure>()),
      );
    });
  });

  group('AuthRepositoryImpl.logout', () {
    test('deletes the saved tokens', () async {
      when(local.clearTokens).thenAnswer((_) async {});

      await repository.logout();

      verify(local.clearTokens).called(1);
    });

    test('throws UnknownFailure when deleting the tokens fails', () async {
      when(local.clearTokens).thenThrow(Exception('storage error'));

      await expectLater(repository.logout(), throwsA(isA<UnknownFailure>()));
    });
  });
}
