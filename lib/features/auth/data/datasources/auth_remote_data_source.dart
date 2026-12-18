import 'package:dio/dio.dart';
import 'package:shoplite/core/network/api_endpoints.dart';
import 'package:shoplite/features/auth/data/models/login_response_dto.dart';
import 'package:shoplite/features/auth/data/models/user_dto.dart';

/// Talks to the DummyJSON auth endpoints.
///
/// It only sends requests and parses JSON. It does not catch errors:
/// a DioException goes up to the repository, which turns it into a Failure.
class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._dio);

  final Dio _dio;

  /// POST /auth/login. Returns the user and both tokens.
  Future<LoginResponseDto> login({
    required String username,
    required String password,
  }) async {
    // <Map<String, dynamic>> tells dio what type response.data will be.
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.login,
      // dio turns this Map into a JSON body for us.
      data: {'username': username, 'password': password},
    );

    // A 200 response always has a body, so `!` is safe here. If it is
    // missing anyway, the repository's catch-all turns it into UnknownFailure.
    return LoginResponseDto.fromJson(response.data!);
  }

  /// GET /auth/me. Returns the user that owns [accessToken].
  Future<UserDto> getMe() async {
      final response = await _dio.get<Map<String,dynamic>>(ApiEndpoints.me);

     // Same as login: a 200 response always has a body.
      return UserDto.fromJson(response.data!);
  }
}
