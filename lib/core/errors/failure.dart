sealed class Failure implements Exception {
  /// Friendly text the screen can show to the user.
  final String message;

  const Failure(this.message);

  // Makes logs readable, e.g. "ServerFailure: Invalid credentials".
  @override
  String toString() => '$runtimeType: $message';
}

/// No internet, a timeout, or the server could not be reached.
final class NetworkFailure extends Failure {
  const NetworkFailure()
    : super('No internet connection. Please check your network and try again.');
}

/// The API answered with an error status (4xx or 5xx).
/// Carries the API's own message, e.g. "Invalid credentials".
final class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

/// Anything we did not expect, such as bad JSON or a bug.
final class UnknownFailure extends Failure {
  const UnknownFailure() : super('Something went wrong. Please try again.');
}

/// Turns any error into text that is safe to show to the user.
String failureMessage(Object error) => switch (error) {
  Failure(:final message) => message,
  // Not a Failure means a bug: never show the raw exception text.
  _ => const UnknownFailure().message,
};
