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
}
