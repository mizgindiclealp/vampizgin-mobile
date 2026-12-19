import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/strings.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_providers.dart';

class VampizginApp extends ConsumerWidget {
  const VampizginApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final theme = ref.watch(currentUserProvider).value?.settings.theme ?? 'dark';
    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // Varsayılan tema koyu (docs/05 §1.1). Ayarlar ekranı (S25) ile değiştirilebilecek.
      themeMode: theme == 'light' ? ThemeMode.light : ThemeMode.dark,
      routerConfig: router,
      scaffoldMessengerKey: rootMessengerKey,
    );
  }
}
