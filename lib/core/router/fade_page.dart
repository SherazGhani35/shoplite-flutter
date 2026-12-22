import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A page that fades in instead of sliding/zooming. Used where the
/// redirect switches the screen (Splash, Login, tabs), not the user.
CustomTransitionPage<void> fadePage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}
