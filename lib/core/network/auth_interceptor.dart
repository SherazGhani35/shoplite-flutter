import 'package:dio/dio.dart';

/// A function that returns the saved access token, or null if there is none.
typedef TokenReader = Future<String?> Function();

/// Adds `Authorization: Bearer <token>` to every request when a token exists.
///
/// It gets a function, not AuthLocalDataSource, so core/ doesn't depend
/// on the auth feature.
///
/// QueuedInterceptor runs requests through this one at a time. That's not
/// needed yet, but the token refresh we add later needs it.

class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({required this._readToken});

  final TokenReader _readToken;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    String? token;
    try {
      token = await _readToken();
    } catch (_) {
      // Storage could not be read: send the request without a token.
      // The server answers 401, which the repository handles.
    }

    // No token (e.g. during login): send the request unchanged
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    // Pass the request on. Without this call it would never be sent.
    handler.next(options);
  }
}
