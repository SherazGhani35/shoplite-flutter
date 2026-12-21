import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shoplite/core/errors/failure.dart';
import 'package:shoplite/core/theme/app_sizes.dart';
import 'package:shoplite/core/theme/app_spacing.dart';
import 'package:shoplite/core/widgets/loading_button.dart';
import 'package:shoplite/features/auth/presentation/providers/session_notifier.dart';

/// First screen on app start, while the session checks the saved token.
///
/// It never navigates by itself: the router's redirect moves the user to
/// Login or Home as soon as the session has an answer.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionNotifierProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            child: Column(
              // Only as tall as its children, so Center can center it.
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  'assets/images/logo.svg',
                  width: AppSizes.logoSize,
                  height: AppSizes.logoSize,
                  // Decorative: the "ShopLite" text already says the name.
                  excludeFromSemantics: true,
                ),
                const SizedBox(height: AppSpacing.md),
                Text('ShopLite', style: textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.xl),
                session.when(
                  // The router is about to leave this screen: keep the
                  // spinner, so the layout doesn't jump during the switch.
                  data: (_) => const CircularProgressIndicator(),
                  loading: () => const CircularProgressIndicator(),
                  error: (error, _) => _SessionError(
                    message: failureMessage(error),
                    // True while a retry runs: the button shows a spinner.
                    isRetrying: session.isLoading,
                    onRetry: ref.read(sessionNotifierProvider.notifier).retry,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Error message with a Retry button, e.g. when there is no internet.
class _SessionError extends StatelessWidget {
  const _SessionError({
    required this.message,
    required this.isRetrying,
    required this.onRetry,
  });

  final String message;
  final bool isRetrying;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        LoadingButton(
          label: 'Retry',
          isLoading: isRetrying,
          onPressed: onRetry,
        ),
      ],
    );
  }
}
