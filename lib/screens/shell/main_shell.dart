import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/strings.dart';
import '../../core/permissions/app_permission.dart';
import '../../core/router/app_routes.dart';
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../repositories/auth_repository.dart';
import '../../widgets/common/avatar_circle.dart';

/// Kabuktaki ekranlar menüyü (Drawer) açabilsin diye.
final shellScaffoldKey = GlobalKey<ScaffoldState>();

/// Ana kabuk: alt navigasyon + yan menü – docs/05-ui-ux-guidelines.md §3
class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      // Aynı sekmeye tekrar basılırsa sekmenin başına dön.
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    final suspended = user?.status == UserStatus.suspended;

    return Scaffold(
      key: shellScaffoldKey,
      drawer: const _AppDrawer(),
      body: Column(
        children: [
          if (suspended) const _SuspendedBanner(), // FR-AUTH-08
          Expanded(child: navigationShell),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onTap,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: AppStrings.navHome,
          ),
          NavigationDestination(
            icon: Icon(Icons.style_outlined),
            selectedIcon: Icon(Icons.style_rounded),
            label: AppStrings.navCards,
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events_rounded),
            label: AppStrings.navLeaderboard,
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: AppStrings.navProfile,
          ),
        ],
      ),
    );
  }
}

class _SuspendedBanner extends StatelessWidget {
  const _SuspendedBanner();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.error.withValues(alpha: 0.2),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(Icons.gpp_maybe_rounded, color: scheme.error),
              const SizedBox(width: 12),
              const Expanded(
                child: Text('Hesabın askıya alındı. Oda kuramaz ve oyunlara katılamazsın.'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Yan menü. Yönetim bağlantıları yalnızca yetkisi olana görünür (docs/06 §3 "Menü bazında").
class _AppDrawer extends ConsumerWidget {
  const _AppDrawer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    final perms = ref.watch(currentPermissionsProvider).value ?? const <AppPermission>{};
    bool can(AppPermission p) => perms.contains(p);

    void go(AppRoute r) {
      Navigator.of(context).pop();
      context.push(r.demo);
    }

    final adminLinks = <(AppRoute, IconData, bool)>[
      (AppRoute.admin, Icons.insights_rounded, can(AppPermission.statsRead)),
      (AppRoute.adminUsers, Icons.manage_accounts_rounded, can(AppPermission.userReadAll)),
      (AppRoute.adminCards, Icons.style_rounded,
          can(AppPermission.cardCreate) || can(AppPermission.cardUpdate)),
      (AppRoute.adminGameRoles, Icons.theater_comedy_rounded, can(AppPermission.gameRoleManage)),
      (AppRoute.adminReports, Icons.report_rounded, can(AppPermission.reportManage)),
    ].where((e) => e.$3).toList();

    return NavigationDrawer(
      children: [
        if (user != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
            child: Row(
              children: [
                AvatarCircle(avatarId: user.avatarId, size: 52),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.displayName, style: Theme.of(context).textTheme.titleMedium),
                      Text('@${user.username} · ${_roleLabel(user.role)}',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const Divider(indent: 24, endIndent: 24),
        _tile(context, Icons.notifications_outlined, AppRoute.notifications, go),
        if (can(AppPermission.roomJoin)) _tile(context, Icons.group_outlined, AppRoute.friends, go),
        _tile(context, Icons.history_rounded, AppRoute.history, go),
        _tile(context, Icons.menu_book_outlined, AppRoute.rules, go),
        _tile(context, Icons.settings_outlined, AppRoute.settings, go),
        if (adminLinks.isNotEmpty) ...[
          const Divider(indent: 24, endIndent: 24),
          const Padding(
            padding: EdgeInsets.fromLTRB(28, 8, 16, 8),
            child: Text('🛡️ Yönetim'),
          ),
          for (final (r, icon, _) in adminLinks) _tile(context, icon, r, go),
        ],
        const Divider(indent: 24, endIndent: 24),
        _tile(context, Icons.map_outlined, AppRoute.devScreens, go),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 28),
          leading: const Icon(Icons.logout_rounded),
          title: const Text('Çıkış yap'),
          onTap: () async {
            Navigator.of(context).pop();
            await ref.read(authRepositoryProvider).signOut(); // FR-AUTH-04
          },
        ),
      ],
    );
  }

  Widget _tile(BuildContext context, IconData icon, AppRoute r, void Function(AppRoute) go) =>
      ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 28),
        leading: Icon(icon),
        title: Text(r.title),
        onTap: () => go(r),
      );

  static String _roleLabel(SystemRole r) => switch (r) {
        SystemRole.admin => 'Sistem Yöneticisi',
        SystemRole.designer => 'Kart Tasarımcısı',
        SystemRole.moderator => 'Moderatör',
        SystemRole.player => 'Oyuncu',
        SystemRole.spectator => 'İzleyici',
      };
}
