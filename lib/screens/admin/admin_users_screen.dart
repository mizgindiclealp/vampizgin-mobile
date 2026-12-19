import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/labels.dart';
import '../../core/permissions/app_permission.dart';
import '../../core/utils/user_status.dart';
import '../../models/models.dart';
import '../../providers/admin_providers.dart';
import '../../providers/auth_providers.dart';
import '../../providers/social_providers.dart';
import '../../repositories/report_repository.dart';
import '../../repositories/role_repository.dart';
import '../../widgets/common/avatar_circle.dart';
import '../../widgets/state_views/empty_view.dart';
import '../../widgets/state_views/error_view.dart';
import '../../widgets/state_views/loading_view.dart';
import 'admin_common.dart';

Color roleColor(SystemRole r) => switch (r) {
      SystemRole.admin => const Color(0xFFE8B04B),
      SystemRole.designer => const Color(0xFFA855F7),
      SystemRole.moderator => const Color(0xFF3B82F6),
      SystemRole.player => const Color(0xFF4CAF50),
      SystemRole.spectator => const Color(0xFF9AA0A6),
    };

Color statusColor(UserStatus s) => switch (s) {
      UserStatus.active => const Color(0xFF4CAF50),
      UserStatus.warned => const Color(0xFFE8B04B),
      UserStatus.suspended => const Color(0xFFC62828),
    };

/// S28 – Kullanıcı ve Rol Yönetimi. FR-ADMIN-01 … 03 – docs/modules/admin.md §3
class AdminUsersScreen extends ConsumerWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canMatrix = ref.watch(hasPermissionProvider(AppPermission.roleManage));
    return DefaultTabController(
      length: canMatrix ? 2 : 1,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kullanıcılar ve Roller'),
          bottom: canMatrix
              ? const TabBar(tabs: [Tab(text: 'Kullanıcılar'), Tab(text: 'Rol & Yetki Matrisi')])
              : null,
        ),
        body: canMatrix
            ? const TabBarView(children: [_UsersTab(), _MatrixTab()])
            : const _UsersTab(),
      ),
    );
  }
}

class _UsersTab extends ConsumerStatefulWidget {
  const _UsersTab();

  @override
  ConsumerState<_UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends ConsumerState<_UsersTab> {
  String _q = '';
  SystemRole? _role;
  UserStatus? _status;

  @override
  Widget build(BuildContext context) {
    final users = ref.watch(allUsersProvider);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Kullanıcı adı ara',
              prefixIcon: Icon(Icons.search_rounded),
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              for (final r in SystemRole.values)
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: FilterChip(
                    label: Text(Labels.role(r)),
                    selected: _role == r,
                    onSelected: (v) => setState(() => _role = v ? r : null),
                  ),
                ),
              const VerticalDivider(),
              for (final s in UserStatus.values)
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: FilterChip(
                    label: Text(Labels.status(s)),
                    selected: _status == s,
                    onSelected: (v) => setState(() => _status = v ? s : null),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: users.when(
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(onRetry: () => ref.invalidate(allUsersProvider)),
            data: (all) {
              final list = all
                  .where((u) => _q.isEmpty || u.username.contains(_q) || u.displayName.toLowerCase().contains(_q))
                  .where((u) => _role == null || u.role == _role)
                  .where((u) => _status == null || u.status == _status)
                  .toList();
              if (list.isEmpty) return const EmptyView(icon: Icons.person_search_rounded, title: 'Eşleşen kullanıcı yok');
              return ListView.separated(
                itemCount: list.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final u = list[i];
                  return ListTile(
                    leading: AvatarCircle(avatarId: u.avatarId, size: 40),
                    title: Text(u.displayName),
                    subtitle: Text('@${u.username}'),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        TagChip(Labels.role(u.role), color: roleColor(u.role)),
                        if (u.status != UserStatus.active) ...[
                          const SizedBox(height: 4),
                          TagChip(Labels.status(u.status), color: statusColor(u.status)),
                        ],
                      ],
                    ),
                    onTap: () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      showDragHandle: true,
                      builder: (_) => UserAdminSheet(uid: u.uid),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Kullanıcı detayı: rol değiştir, askıyı kaldır, denetim geçmişi
class UserAdminSheet extends ConsumerWidget {
  const UserAdminSheet({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final u = ref.watch(userProvider(uid)).value;
    final me = ref.watch(currentUserProvider).value;
    final canRole = ref.watch(hasPermissionProvider(AppPermission.userRoleChange));
    final canModerate = ref.watch(hasPermissionProvider(AppPermission.userModerate));
    final logs = canRole || canModerate ? ref.watch(moderationLogsProvider(uid)).value : null;
    if (u == null || me == null) return const SizedBox(height: 200, child: LoadingView());
    final isSelf = u.uid == me.uid;
    final iAmAdmin = me.role == SystemRole.admin;
    final theme = Theme.of(context);

    Future<void> changeRole(SystemRole to) async {
      if (to == u.role) return;
      final ok = await confirmAction(
        context,
        title: 'Rol değiştirilsin mi?',
        message: '${u.displayName}: ${Labels.role(u.role)} → ${Labels.role(to)}',
      );
      if (!ok || !context.mounted) return;
      await runAdminAction(
        context,
        () => ref.read(roleRepositoryProvider).changeUserRole(actorId: me.uid, targetUid: u.uid, from: u.role, to: to),
        success: 'Rol güncellendi, kullanıcı bilgilendirildi',
      );
    }

    Future<void> unsuspend() async {
      final reason = await askReason(context, title: 'Askıyı kaldır', initial: 'Askı süresi bitti / itiraz kabul edildi', confirmLabel: 'Kaldır');
      if (reason == null || !context.mounted) return;
      await runAdminAction(
        context,
        () => ref.read(reportRepositoryProvider).unsuspend(actorId: me.uid, targetUid: u.uid, reason: reason),
        success: 'Askı kaldırıldı',
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: AvatarCircle(avatarId: u.avatarId, size: 48),
              title: Text(u.displayName, style: theme.textTheme.titleLarge),
              subtitle: Text('@${u.username} · ${u.email}'),
              trailing: IconButton(
                tooltip: 'Profili aç',
                icon: const Icon(Icons.open_in_new_rounded),
                onPressed: () {
                  Navigator.pop(context);
                  context.push('/user/${u.uid}');
                },
              ),
            ),
            Wrap(spacing: 8, children: [
              TagChip(Labels.role(u.role), color: roleColor(u.role)),
              TagChip(
                u.isSuspendedNow
                    ? 'Askıda${u.suspendedUntil == null ? ' (kalıcı)' : ' · ${u.suspendedUntil!.day}.${u.suspendedUntil!.month} ${u.suspendedUntil!.hour.toString().padLeft(2, '0')}:${u.suspendedUntil!.minute.toString().padLeft(2, '0')}'}'
                    : Labels.status(u.status == UserStatus.suspended ? UserStatus.active : u.status),
                color: statusColor(u.isSuspendedNow ? UserStatus.suspended : u.status),
              ),
            ]),
            const SizedBox(height: 16),
            if (canRole) ...[
              Text('Rol', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              if (isSelf)
                const Text('Kendi rolünü değiştiremezsin.')
              else if (u.role == SystemRole.admin && !iAmAdmin)
                const Text('Adminin rolünü yalnızca admin değiştirebilir.')
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final r in SystemRole.values)
                      if (r != SystemRole.admin || iAmAdmin)
                        ChoiceChip(
                          label: Text(Labels.role(r)),
                          selected: u.role == r,
                          onSelected: (_) => changeRole(r),
                        ),
                  ],
                ),
              const SizedBox(height: 16),
            ],
            if (canModerate && u.isSuspendedNow && !isSelf)
              FilledButton.tonalIcon(
                onPressed: unsuspend,
                icon: const Icon(Icons.lock_open_rounded),
                label: const Text('Askıyı kaldır'),
              ),
            if (logs != null) ...[
              const SizedBox(height: 16),
              Text('Denetim geçmişi', style: theme.textTheme.titleSmall),
              if (logs.isEmpty) const Padding(padding: EdgeInsets.all(8), child: Text('Kayıt yok.')),
              for (final l in logs)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.history_edu_rounded),
                  title: Text('${Labels.moderation(l.action)}${l.newValue == null ? '' : ' → ${l.newValue}'}'),
                  subtitle: Text(l.reason),
                  trailing: Text(l.createdAt == null ? '' : '${l.createdAt!.day}.${l.createdAt!.month}'),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Rol & Yetki Matrisi – satır yetki, sütun rol (role.manage)
class _MatrixTab extends ConsumerWidget {
  const _MatrixTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roles = ref.watch(rolesProvider);
    final perms = ref.watch(permissionDefsProvider);
    if (roles.isLoading || perms.isLoading) return const LoadingView();
    if (roles.hasError || perms.hasError) {
      return ErrorView(onRetry: () {
        ref.invalidate(rolesProvider);
        ref.invalidate(permissionDefsProvider);
      });
    }
    final rs = roles.value!;
    final ps = perms.value!;
    if (rs.isEmpty || ps.isEmpty) {
      return const EmptyView(icon: Icons.grid_off_rounded, title: 'Rol / yetki verisi yok', message: 'Önce başlangıç verisini yükle.');
    }

    Future<void> toggle(RoleDef r, String key, bool on) async {
      final next = [...r.permissions.where((p) => p != key), if (on) key];
      final verb = on ? 'verilsin' : 'kaldırılsın';
      final ok = await confirmAction(
        context,
        title: 'Yetki $verb mi?',
        message: '${r.name}: $key',
        destructive: !on,
      );
      if (!ok || !context.mounted) return;
      await runAdminAction(context, () => ref.read(roleRepositoryProvider).setRolePermissions(r.key, next),
          success: 'Matris güncellendi – kullanıcıların menüsü anında değişir');
    }

    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text('Admin her yetkiye sahiptir; admin sütunundaki role.manage kilitlidir.'),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 12,
                headingRowHeight: 64,
                columns: [
                  const DataColumn(label: Text('Yetki')),
                  for (final r in rs) DataColumn(label: RotatedBox(quarterTurns: 3, child: Text(r.name, style: const TextStyle(fontSize: 12)))),
                ],
                rows: [
                  for (final p in ps)
                    DataRow(cells: [
                      DataCell(Tooltip(message: p.description, child: Text(p.key, style: const TextStyle(fontFamily: 'monospace', fontSize: 12)))),
                      for (final r in rs)
                        DataCell(
                          r.key == 'admin'
                              ? const Icon(Icons.lock_rounded, size: 18)
                              : Checkbox(
                                  value: r.permissions.contains(p.key),
                                  onChanged: (v) => toggle(r, p.key, v ?? false),
                                ),
                        ),
                    ]),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
