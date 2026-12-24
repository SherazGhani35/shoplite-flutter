/// All route paths in one place, so a typo can't create a broken link.
///
/// Use these instead of writing '/login' by hand:
/// context.go(RoutePaths.login)
abstract final class RoutePaths {
  static const login = '/login';

  static const splash = '/splash';

  // Bottom navigation tabs (one branch each in the StatefulShellRoute).

  static const home = '/home';

  static const cart = '/cart';

  static const profile = '/profile';
}
