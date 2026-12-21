import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shoplite/core/router/app_router.dart';

import 'core/theme/app_theme.dart';

void main() {
  // ProviderScope stores the state of every Riverpod provider in the app.
  runApp(const ProviderScope(child: ShopLiteApp()));
}

class ShopLiteApp extends ConsumerWidget {
  const ShopLiteApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'ShopLite',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
