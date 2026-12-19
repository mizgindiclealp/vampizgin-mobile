import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/strings.dart';
import '../../core/permissions/app_permission.dart';
import '../../core/router/app_routes.dart';
import '../../game_engine/level_calculator.dart';
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/room_providers.dart';
import '../../providers/social_providers.dart';
import '../../widgets/common/avatar_circle.dart';
import '../../widgets/state_views/empty_view.dart';
import '../../widgets/state_views/error_view.dart';
import '../room/room_actions.dart';
import '../shell/main_shell.dart';

/// S05 – Ana Sayfa (Dashboard) – docs/05 §5, docs/modules/room-lobby.md §3
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    final canCreate = ref.watch(hasPermissionProvider(AppPermission.roomCreate));
    final canJoin = ref.watch(hasPermissionProvider(AppPermission.roomJoin));
    final myRooms = ref.watch(myNarratedRoomsProvider).value ?? const [];
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Menü',
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => shellScaffoldKey.currentState?.openDrawer(),
        ),
        title: Text(
          AppStrings.appName.toUpperCase(),
          style: theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.secondary, letterSpacing: 3),
        ),
        actions: [
          IconButton(
            tooltip: 'Bildirimler',
            icon: Badge(
              isLabelVisible: (ref.watch(unreadCountProvider).value ?? 0) > 0,
              label: Text('${ref.watch(unreadCountProvider).value ?? 0}'),
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () => context.push(AppRoute.notifications.path),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(publicRoomsProvider),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (user != null) _ProfileHeader(user: user),
            const SizedBox(height: 16),
            for (final r in myRooms)
              Card(
                color: theme.colorScheme.primary.withValues(alpha: 0.18),
                child: ListTile(
                  leading: const Icon(Icons.door_front_door_outlined),
                  title: Text('Odan açık: ${r.code}'),
                  subtitle: Text(r.status == RoomStatus.inGame ? 'Oyun sürüyor' : '${r.memberCount} oyuncu bekliyor'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/room/${r.id}'),
                ),
              ),
            if (canCreate || canJoin)
              Row(
                children: [
                  if (canCreate)
                    Expanded(
                      child: _BigButton(
                        icon: Icons.add_home_rounded,
                        label: 'Oda Kur',
                        color: theme.colorScheme.primary,
                        onTap: () => context.push(AppRoute.roomCreate.path),
                      ),
                    ),
                  if (canCreate && canJoin) const SizedBox(width: 12),
                  if (canJoin)
                    Expanded(
                      child: _BigButton(
                        icon: Icons.vpn_key_rounded,
                        label: 'Odaya Katıl',
                        color: theme.colorScheme.secondary,
                        onTap: () => context.push(AppRoute.roomJoin.path),
                      ),
                    ),
                ],
              )
            else
              const Card(
                child: ListTile(
                  leading: Icon(Icons.visibility_outlined),
                  title: Text('İzleyici modundasın'),
                  subtitle: Text('Açık odaları, kart kataloğunu ve liderlik tablosunu görebilirsin.'),
                ),
              ),
            const SizedBox(height: 24),
            Text('Açık Odalar', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            _PublicRooms(canJoin: canJoin),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends ConsumerWidget {
  const _ProfileHeader({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final stats = ref.watch(myStatsProvider).value;
    final xp = stats?.xp ?? 0;
    final level = LevelCalculator.levelFor(xp);
    final from = LevelCalculator.xpForLevel(level);
    final to = LevelCalculator.xpForLevel(level + 1);
    final progress = to == from ? 0.0 : (xp - from) / (to - from);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            AvatarCircle(avatarId: user.avatarId, size: 64),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Merhaba, ${user.displayName}', style: theme.textTheme.titleMedium),
                  Text(
                    '${LevelCalculator.titleFor(level)} · Seviye $level',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.secondary),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      minHeight: 8,
                      color: theme.colorScheme.secondary,
                      backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('$xp / $to XP', style: theme.textTheme.labelSmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BigButton extends StatelessWidget {
  const _BigButton({required this.icon, required this.label, required this.color, required this.onTap});

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.2),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          height: 110,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color, width: 1.5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 36, color: color),
              const SizedBox(height: 8),
              Text(label, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        ),
      ),
    );
  }
}

class _PublicRooms extends ConsumerWidget {
  const _PublicRooms({required this.canJoin});

  final bool canJoin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rooms = ref.watch(publicRoomsProvider);
    final myUid = ref.watch(currentUserProvider).value?.uid;
    return rooms.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => ErrorView(onRetry: () => ref.invalidate(publicRoomsProvider)),
      data: (list) {
        final others = list.where((r) => r.narratorId != myUid).toList();
        if (others.isEmpty) {
          return const EmptyView(
            icon: Icons.nights_stay_outlined,
            title: 'Şu an açık oda yok',
            message: 'Kendi odanı kur, arkadaşlarına kodu gönder!',
          );
        }
        return Column(
          children: [
            for (final r in others)
              Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text(r.code.substring(0, 2))),
                  title: Text('${r.narratorName} anlatıyor'),
                  subtitle: Text('Kod: ${r.code} · ${r.memberCount}/${r.settings.maxPlayers} oyuncu'),
                  trailing: canJoin ? const Icon(Icons.login_rounded) : null,
                  onTap: canJoin ? () => joinAndOpenLobby(context, ref, r) : null,
                ),
              ),
          ],
        );
      },
    );
  }
}
