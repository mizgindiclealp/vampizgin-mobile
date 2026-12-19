import 'package:flutter/material.dart';

import '../../core/constants/strings.dart';
import '../../widgets/state_views/loading_view.dart';

/// S01 – Splash. Yönlendirmeyi router (redirect) yapar: oturum durumu belli olunca
/// /login veya /home'a geçilir. – docs/modules/auth.md §3
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🧛', style: TextStyle(fontSize: 72)),
            const SizedBox(height: 12),
            Text(
              AppStrings.appName.toUpperCase(),
              style: theme.textTheme.displaySmall?.copyWith(
                color: theme.colorScheme.secondary,
                letterSpacing: 4,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              AppStrings.tagline,
              style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 48),
            const SizedBox(height: 80, child: LoadingView(message: null)),
          ],
        ),
      ),
    );
  }
}
