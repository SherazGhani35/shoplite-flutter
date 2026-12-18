import 'package:dio/dio.dart';
import 'package:shoplite/core/errors/failure.dart';
import 'package:shoplite/core/network/dio_error_mapper.dart';
import 'package:shoplite/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:shoplite/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:shoplite/features/auth/domain/entities/user.dart';
import 'package:shoplite/features/auth/domain/repositories/auth_repository.dart';

/// Real AuthRepository: API through the remote source, tokens through the
/// local source. Every error leaves this class as a Failure.
class AuthRepositoryImpl implements AuthRepository {
  // Named parameters: two data sources side by side are easy to mix up.
  // Private fields can't be named parameters (`this._remote`), so the
  // initializer list after `:` copies them in.
  const AuthRepositoryImpl({required this._remote, required this._local});

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  @override
  Future<User> login({
    required String username,
    required String password,
  }) async {
    try {
      final dto = await _remote.login(username: username, password: password);

      // Save the tokens before returning, so the user is fully logged in
      // when the screen gets the result.
      await _local.saveTokens(
        accessToken: dto.accessToken,
        refreshToken: dto.refreshToken,
      );

      // Tokens stay here; only the User goes up to presentation.
      return dto.toEntity();
    } on DioException catch (e) {
      // Network or API error: Network / Server / Unknown failure.
      throw e.toFailure();
    } catch (_) {
      // Anything else: bad JSON, a storage error, a null body.
      throw const UnknownFailure();
    }
  }

  @override
  Future<User?> getCurrentUser() async {
    try {
      // No saved token: no one is logged in. No internet needed.
      final token = await _local.getAccessToken();
      if (token == null) return null;

      // AuthInterceptor adds the saved token to this request.
      final dto = await _remote.getMe();
      return dto.toEntity();
    } on DioException catch (e) {
      // 401: the saved token is invalid or expired. Delete it, so the
      // user is treated as logged out and goes to Login.
      if (e.response?.statusCode == 401) {
        // Its own try: an error thrown inside a catch block is NOT caught
        // by the catch (_) below, so it would escape as a raw exception.
        try {
          await _local.clearTokens();
        } catch (_) {
          // The token is bad either way, so still treat the user as
          // logged out. At worst the next start gets another 401.
        }
        return null;
      }

      // No internet or server error: we couldn't check. The session
      // shows the error with a Retry button (option a).
      throw e.toFailure();
    } catch (_) {
      // Anything else: bad JSON, a storage error, a null body.
      throw const UnknownFailure();
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _local.clearTokens();
    } catch (_) {
      // Keep the rule: every error leaves this class as a Failure.
      throw const UnknownFailure();
    }
  }
}
