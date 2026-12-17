import 'package:material_ui/material_ui.dart';
import 'package:shoplite/core/theme/app_sizes.dart';

/// Primary button that shows a spinner and can't be pressed while
/// [isLoading] is true, so a form is never submitted twice.
class LoadingButton extends StatelessWidget {
  const LoadingButton({
    super.key,
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  final String label;
  final bool isLoading;

  /// Null disables the button, for example while a field is empty.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? SizedBox.square(
              dimension: AppSizes.buttonSpinner,
              child: CircularProgressIndicator(
                strokeWidth: AppSizes.buttonSpinnerStroke,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                semanticsLabel: 'Loading',
              ),
            )
          : Text(label),
    );
  }
}
