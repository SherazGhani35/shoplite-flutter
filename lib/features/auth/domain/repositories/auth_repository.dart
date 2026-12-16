import 'package:shoplite/features/auth/domain/entities/user.dart';

/// What the app can do with authentication.
///
/// Presentation (the notifier) depends only on this interface.
/// The data layer provides the real implementation, AuthRepositoryImpl.
abstract interface class AuthRepository {
  /// Logs in with [username] and [password], saves the tokens,
  /// and returns the logged-in user.
  ///
  /// Throws a Failure (from core/errors) when login does not work.
  Future<User> login({required String username, required String password});
}
