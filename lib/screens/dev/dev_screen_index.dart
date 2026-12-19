import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/strings.dart';
import '../../core/router/app_router.dart';
import '../../core/router/app_routes.dart';

/// GELİŞTİRME ARACI: Tüm ekranlara tek yerden erişim. Teslimden önce kaldırılacak.
/// (Başlangıç verisi butonu S27 Yönetim Paneli'ne taşındı – prompts/10-admin.md)
class DevScreenIndex extends ConsumerWidget {
  const DevScreenIndex({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routes = AppRoute.values.where((r) => r != AppRoute.devScreens).toList();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.devScreenIndex)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          for (final r in routes) ...[
            ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.25),
                child: Text(
                  r.screenId.replaceAll('S', ''),
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
              title: Text(r.title),
              subtitle: Text(r.path, style: const TextStyle(fontFamily: 'monospace')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => shellRoutes.contains(r) ? context.go(r.demo) : context.push(r.demo),
            ),
            const Divider(height: 1, indent: 72),
          ],
        ],
      ),
    );
  }
}
