import 'package:material_ui/material_ui.dart';
import 'package:shoplite/core/errors/failure.dart';
import 'package:shoplite/core/theme/app_spacing.dart';

/// Below the grid: a spinner while a page loads, or Retry if it failed.
class LoadMoreFooter extends StatelessWidget {
  const LoadMoreFooter({
    super.key,
    required this.isLoading,
    required this.failure,
    required this.onRetry,
  });

  final bool isLoading;
  final Failure? failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final failure = this.failure;

    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.only(top: AppSpacing.lg),
        child: Center(
          child: CircularProgressIndicator(
            semanticsLabel: 'Loading more products',
          ),
        ),
      );
    }

    if (failure != null) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.lg),
        child: Column(
          children: [
            Text(
              failure.message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
