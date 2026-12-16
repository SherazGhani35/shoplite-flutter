import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shoplite/core/network/api_endpoints.dart';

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
