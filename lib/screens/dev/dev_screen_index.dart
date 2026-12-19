import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/router/app_router.dart';
import '../../core/router/app_routes.dart';
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../services/seed_service.dart';

/// GELİŞTİRME ARACI: Tüm ekranlara tek yerden erişim + (admin için) başlangıç verisi yükleme.
/// Teslimden önce kaldırılacak; seed butonu S27 Yönetim Paneli'ne taşınacak (prompts/10-admin.md).
class DevScreenIndex extends ConsumerWidget {
  const DevScreenIndex({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routes = AppRoute.values.where((r) => r != AppRoute.devScreens).toList();
    final theme = Theme.of(context);
    final isAdmin = ref.watch(currentUserProvider).value?.role == SystemRole.admin;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.devScreenIndex)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          if (isAdmin) const _SeedCard(),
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

class _SeedCard extends ConsumerStatefulWidget {
  const _SeedCard();

  @override
  ConsumerState<_SeedCard> createState() => _SeedCardState();
}

class _SeedCardState extends ConsumerState<_SeedCard> {
  bool _loading = false;

  Future<void> _seed() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Başlangıç verisi yüklensin mi?'),
        content: const Text(
          '5 rol, 17 yetki, 11 karakter rolü, 1 kart seti, 13 kart, 6 başarım ve 1 sezon '
          'Firestore\'a yazılacak. Aynı kimlikli kayıtların üzerine yazılır.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Yükle')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _loading = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(seedServiceProvider).seedAll();
      messenger.showSnackBar(const SnackBar(content: Text('Başlangıç verisi yüklendi 🃏')));
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: ListTile(
        leading: const Icon(Icons.cloud_upload_outlined),
        title: const Text('Başlangıç verisini yükle'),
        subtitle: const Text('Yalnızca admin · roller, kartlar, karakter rolleri'),
        trailing: _loading
            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5))
            : const Icon(Icons.chevron_right),
        onTap: _loading ? null : _seed,
      ),
    );
  }
}
