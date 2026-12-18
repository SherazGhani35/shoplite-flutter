import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shoplite/features/auth/data/providers/auth_providers.dart';
import 'package:shoplite/features/auth/presentation/providers/session_notifier.dart';
import 'package:shoplite/features/auth/domain/entities/user.dart';

/// Runs the login request and holds its state for the Login screen.
///
/// AsyncData(null) = not logged in yet, AsyncLoading = request running,
/// AsyncData(user) = success, AsyncError = failed (holds a Failure).
class LoginNotifier extends AsyncNotifier<User?> {
  // Initial state: nothing has been submitted, so there is no user.
  @override
  FutureOr<User?> build() => null;

  Future<void> login({
    required String username,
    required String password,
  }) async {
    // Ignore a second tap while a request is already running.
    if (state.isLoading) return;

    // Read the session BEFORE the await: if the screen closes while we
    // wait, this notifier is disposed and ref can't be used anymore.
    final session = ref.read(sessionNotifierProvider.notifier);

    state = const AsyncLoading();

    // guard = try/catch: returns AsyncData on Success, AsyncError on a throw.
    final result = await AsyncValue.guard(
      () => ref
          .read(authRepositoryProvider)
          .login(username: username, password: password),
    );

    // Tell the whole app who is logged in. This runs even if the screen
    // closed, because the tokens are already saved.
    if (result case AsyncData(value: final user)) {
      session.setUser(user);
    }

    // The screen may have closed while we waited, which disposes this notifier.
    if (!ref.mounted) return;

    state = result;
  }

  /// Hides the error once the user starts correcting a field.
  void clearError() {
    // Do nothing while a request runs, so its result is not lost.
    if (state.isLoading || !state.hasError) return;
    state = const AsyncData(null);
  }
}

// autoDispose: leaving the Login screen clears the old user or error.
final loginNotifierProvider =
    AsyncNotifierProvider.autoDispose<LoginNotifier, User?>(LoginNotifier.new);
