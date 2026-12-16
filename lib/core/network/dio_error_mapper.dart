import 'package:dio/dio.dart';
import 'package:shoplite/core/errors/failure.dart';

/// Turns a dio error into one of our own Failure types.
///
/// Usage in a repository: `on DioException catch (e) { throw e.toFailure(); }`

extension DioErrorMapper on DioException {
  // A switch expression on an enum must cover every value. If dio adds a
  // new type, this stops compiling, so we can't forget to handle it.
  Failure toFailure() {
    return switch (type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => const NetworkFailure(),

      DioExceptionType.badResponse => ServerFailure(_serverMessage()),

      DioExceptionType.transformTimeout ||
      DioExceptionType.badCertificate ||
      DioExceptionType.cancel ||
      DioExceptionType.unknown => const UnknownFailure(),
    };
  }

  /// Reads "message" from an error body like {"message": "Invalid credentials"}.
  String _serverMessage() {
    // Map pattern: matches only if data is a Map whose "message" is a String,
    // and binds that String to `message` in one step.
    if (response?.data case {'message': final String message}) {
      return message;
    }
    return 'Something went wrong. Please try again.';
  }
}
