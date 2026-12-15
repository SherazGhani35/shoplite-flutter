import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shoplite/core/theme/app_radius.dart';
import 'package:shoplite/core/theme/app_sizes.dart';
import 'package:shoplite/core/theme/app_spacing.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

  // Fires when either field changes. `late` lets it use the controllers above
  // and creates it once, on first use, instead of on every build.
  late final _fieldsListenable = Listenable.merge([
    _usernameController,
    _passwordController,
  ]);

  // Null means no error, so the alert is hidden.
  String? _errorMessage;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    // Close the keyboard so the result is visible.
    FocusScope.of(context).unfocus();

    // TEMPORARY: fake failure to preview the error state. The real request
    // (Riverpod + dio) replaces this and shows the API's message instead.
    setState(() {
      _errorMessage = "Username or password doesn't match our records.";
    });
  }

  // Hides the alert as soon as the user starts correcting a field.
  void _clearError() {
    // Guard: without it, every keystroke would rebuild the whole screen.
    if (_errorMessage == null) return;
    setState(() => _errorMessage = null);
  }

  @override
  Widget build(BuildContext context) {
    // Read the theme once, like MaterialTheme.typography in Compose.
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.lg,
            AppSpacing.screenPadding,
            AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SvgPicture.asset(
                    'assets/images/logo.svg',
                    width: AppSizes.logoSize,
                    height: AppSizes.logoSize,
                    // Decorative: the "ShopLite" text already says the name.
                    excludeFromSemantics: true,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text('ShopLite', style: textTheme.headlineSmall),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Welcome back', style: textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Sign in to continue shopping and track your orders.',
                style: textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Username', style: textTheme.labelLarge),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _usernameController,
                autofillHints: const [AutofillHints.username],
                textInputAction: TextInputAction.next,
                // onChanged fires only when the user types, not when code
                // changes the text.
                onChanged: (_) => _clearError(),
                decoration: const InputDecoration(
                  hintText: 'Enter your username',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Password', style: textTheme.labelLarge),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                onChanged: (_) => _clearError(),
                decoration: InputDecoration(
                  hintText: 'Enter your password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    // Icon-only button: the tooltip is also the TalkBack label.
                    tooltip: _obscurePassword
                        ? 'Show password'
                        : 'Hide password',
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
              ),
              // 16 to the button normally; 12 to the alert when it is shown.
              SizedBox(
                height: _errorMessage == null ? AppSpacing.lg : AppSpacing.md,
              ),
              // If _errorMessage is not null, bind it to `message` (no `!`).
              // The spread `...[]` adds two widgets under one `if`.
              if (_errorMessage case final message?) ...[
                _ErrorAlert(message: message),
                const SizedBox(height: AppSpacing.lg),
              ],
              // Rebuilds only the button when the text changes,
              // not the whole screen.
              ListenableBuilder(
                listenable: _fieldsListenable,
                builder: (context, _) {
                  final canSubmit =
                      _usernameController.text.trim().isNotEmpty &&
                      _passwordController.text.isNotEmpty;
                  return FilledButton(
                    // null disables the button; the theme paints it grey.
                    onPressed: canSubmit ? _submit : null,
                    child: const Text('Log in'),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Red-bordered alert shown above the Log in button when login fails.
class _ErrorAlert extends StatelessWidget {
  const _ErrorAlert({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // liveRegion: TalkBack reads the message as soon as it appears.
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: AppRadius.mdAll,
          border: Border.all(
            color: colorScheme.error,
            width: AppSizes.borderWidth,
          ),
        ),
        child: Row(
          // Keeps the icon level with the first line of text.
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline, color: colorScheme.error),
            const SizedBox(width: AppSpacing.sm),
            // Expanded lets long messages wrap instead of overflowing.
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: colorScheme.error),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
