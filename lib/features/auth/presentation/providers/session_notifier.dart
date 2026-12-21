import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shoplite/features/auth/domain/entities/user.dart';
import 'package:shoplite/features/auth/data/providers/auth_providers.dart';

/// Knows who is logged in, for the whole app.
///
/// AsyncLoading = checking the saved token on app start (splash),
/// AsyncData(null) = logged out, AsyncData(user) = logged in,
/// AsyncError = couldn't check (e.g. no internet), shown with a Retry button.
class SessionNotifier extends AsyncNotifier<User?> {
  @override
  FutureOr<User?> build() {
    // Runs once when the session is first read (at app start).
    // Returning a Future puts the state in AsyncLoading until it completes.
    return ref.watch(authRepositoryProvider).getCurrentUser();
  }

  /// Called after a successful login, so the app knows the user.
  /// No request here: the login response already gave us the user.
  void setUser(User user) {
    state = AsyncData(user);
  }

  /// Deletes the tokens, then marks the user as logged out.
  ///
  /// If deleting fails, the Failure goes to the caller (the screen shows
  /// a message) and the user stays logged in, so state and storage match.
  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(null);
  }

  /// Runs build() again, e.g. from the Retry button after a network error.
  void retry() => ref.invalidateSelf();
}

// No autoDispose: the session lives as long as the app does.
final sessionNotifierProvider = AsyncNotifierProvider<SessionNotifier, User?>(
  SessionNotifier.new,

  retry: (retryCount, error) => null,
);
