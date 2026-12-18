import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shoplite/core/network/api_endpoints.dart';
import 'package:shoplite/core/network/auth_interceptor.dart';
import 'package:shoplite/features/auth/data/providers/auth_providers.dart';

/// One shared Dio instance for the whole app.
///
/// Every data source reads this provider instead of creating its own Dio,
/// so base URL, timeouts and interceptors are set up once.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      // How long to wait to connect, and then for the response.
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      contentType: Headers.jsonContentType,
    ),
  );

  // Adds the saved token to every request. ref.read runs only when a
  // request is sent, so the token is always the latest one.
  dio.interceptors.add(
    AuthInterceptor(
      readToken: () => ref.read(authLocalDataSourceProvider).getAccessToken(),
    ),
  );

  // Prints every request and response in the debug console.
  // kDebugMode is false in release builds, so users' data is never logged.
  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => debugPrint(obj.toString()),
      ),
    );
  }

  ref.onDispose(dio.close);
  return dio;
});
