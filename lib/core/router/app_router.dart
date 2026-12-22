import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shoplite/core/router/fade_page.dart';
import 'package:shoplite/core/router/route_paths.dart';
import 'package:shoplite/core/widgets/main_shell.dart';
import 'package:shoplite/features/auth/domain/entities/user.dart';
import 'package:shoplite/features/auth/presentation/login_screen.dart';
import 'package:shoplite/features/auth/presentation/providers/session_notifier.dart';
import 'package:shoplite/features/auth/presentation/splash_screen.dart';
import 'package:shoplite/features/cart/presentation/cart_screen.dart';
import 'package:shoplite/features/products/presentation/home_screen.dart';
import 'package:shoplite/features/profile/presentation/profile_screen.dart';

/// The app's single GoRouter. The session decides where the user may go.
final routerProvider = Provider<GoRouter>((ref) {
  // Bridge between Riverpod and go_router: go_router only understands
  // Listenables. Every time the session changes, this notifier changes,
  // and go_router runs redirect again.
  final session = ValueNotifier<AsyncValue<User?>>(const AsyncLoading());

  // The top-level Navigator, above the tabs. Screens that must cover the
  // bottom bar (Product detail, Checkout...) will use it as parentNavigatorKey.
  // Created here, not globally: a GlobalKey can belong to only one widget,
  // so each GoRouter needs its own key.
  final rootNavigatorKey = GlobalKey<NavigatorState>();

  // listen, not watch: watch would rebuild this provider and create a new
  // GoRouter on every session change, losing the navigation stack.
  ref.listen(
    sessionNotifierProvider,
    (_, next) => session.value = next,
    // Run once right away, so the router starts with the current state.
    fireImmediately: true,
  );

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: RoutePaths.splash,
    refreshListenable: session,
    redirect: (context, state) {
      final current = session.value;
      final location = state.matchedLocation;

      // Still checking the token, or the check failed: stay on Splash,
      // which shows the spinner or the Retry button.
      if (current.isLoading || current.hasError) {
        return location == RoutePaths.splash ? null : RoutePaths.splash;
      }

      final isLoggedIn = current.value != null;

      // Logged out: Login is the only allowed page.
      if (!isLoggedIn) {
        return location == RoutePaths.login ? null : RoutePaths.login;
      }

      // Logged in but on Splash or Login: go to Home.
      if (location == RoutePaths.splash || location == RoutePaths.login) {
        return RoutePaths.home;
      }

      // null = no redirect, go where the user asked.
      return null;
    },
    routes: [
      // fadePage: the redirect switches these screens, the user didn't
      // navigate, so a soft fade instead of a slide/zoom.
      GoRoute(
        path: RoutePaths.splash,
        pageBuilder: (context, state) =>
            fadePage(key: state.pageKey, child: const SplashScreen()),
      ),
      GoRoute(
        path: RoutePaths.login,
        pageBuilder: (context, state) =>
            fadePage(key: state.pageKey, child: const LoginScreen()),
      ),

      // The 3 bottom tabs. Each branch has its own Navigator (own back
      // stack), and indexedStack keeps all tabs alive when switching.
      StatefulShellRoute.indexedStack(
        // Login -> tabs is chosen by the redirect too, so the same fade.
        pageBuilder: (context, state, navigationShell) => fadePage(
          key: state.pageKey,
          child: MainShell(navigationShell: navigationShell),
        ),
        // Order = tab order in MainShell: 0 Home, 1 Cart, 2 Profile.
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.cart,
                builder: (context, state) => const CartScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  // Free both when the provider is disposed (e.g. at the end of a test).
  ref.onDispose(() {
    router.dispose();
    session.dispose();
  });

  return router;
});
