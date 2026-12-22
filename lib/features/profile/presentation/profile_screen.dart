import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shoplite/features/auth/presentation/providers/session_notifier.dart';

/// Placeholder for the Profile tab. The real screen comes in the profile
/// feature (with the logout confirmation dialog).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: TextButton(
            // read, not watch: we only call a method on tap, we don't
            // need to rebuild when the session changes.
            onPressed: () =>
                ref.read(sessionNotifierProvider.notifier).logout(),
            child: const Text('Log out'),
          ),
        ),
      ),
    );
  }
}
