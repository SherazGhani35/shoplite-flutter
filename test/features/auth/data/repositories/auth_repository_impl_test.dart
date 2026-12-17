import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shoplite/core/errors/failure.dart';
import 'package:shoplite/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:shoplite/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:shoplite/features/auth/data/models/login_response_dto.dart';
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
}
