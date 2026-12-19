import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/router/app_routes.dart';
import '../../game_engine/level_calculator.dart';
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/card_providers.dart';
import '../../providers/room_providers.dart';
import '../../providers/social_providers.dart';
import '../../repositories/social_repository.dart';
import '../../widgets/cards/game_card_view.dart';
import '../../widgets/common/avatar_circle.dart';
import '../../widgets/state_views/error_view.dart';
import '../../widgets/state_views/loading_view.dart';
import '../shell/main_shell.dart';
import 'report_sheet.dart';

/// S18 – Profil. FR-SOCIAL-01, FR-SOCIAL-02, FR-SOCIAL-05, FR-SOCIAL-07 – docs/modules/social.md §3
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key, required this.uid});

  /// 'me' veya kullanıcı uid'si
  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProvider(uid));
    final me = ref.watch(currentUserProvider).value;
    final isMe = uid == 'me' || uid == me?.uid;

    return Scaffold(
      appBar: AppBar(
        leading: isMe && uid == 'me'
            ? IconButton(
                tooltip: 'Menü',
                icon: const Icon(Icons.menu_rounded),
                onPressed: () => shellScaffoldKey.currentState?.openDrawer(),
              )
            : null,
        title: const Text('Profil'),
        actions: [
          if (isMe)
            IconButton(
              tooltip: 'Profili düzenle',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push(AppRoute.profileEdit.path),
            ),
        ],
      ),
      body: userAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(onRetry: () => ref.invalidate(userProvider(uid))),
        data: (user) => user == null
            ? const ErrorView(message: 'Kullanıcı bulunamadı.')
            : _ProfileBody(user: user, isMe: isMe, uidKey: uid),
      ),
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody({required this.user, required this.isMe, required this.uidKey});

  final AppUser user;
  final bool isMe;
  final String uidKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final stats = ref.watch(statsProvider(uidKey)).value;
    final roles = ref.watch(gameRolesByKeyProviderForProfile);
    final cards = ref.watch(cardsByIdProvider);
    final achievements = {for (final a in ref.watch(achievementsProvider).value ?? const <Achievement>[]) a.key: a};
    final earned = ref.watch(userAchievementsProvider(uidKey)).value ?? const <UserAchievement>[];
    final xp = stats?.xp ?? 0;
    final level = LevelCalculator.levelFor(xp);
    final games = stats?.gamesPlayed ?? 0;
    final wins = stats?.wins ?? 0;
    final showcase = cards[user.showcaseCardId];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(child: AvatarCircle(avatarId: user.avatarId, size: 96)),
        const SizedBox(height: 12),
        Text(user.displayName, textAlign: TextAlign.center, style: theme.textTheme.headlineSmall),
        Text('@${user.username}', textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
        const SizedBox(height: 4),
        Text('${LevelCalculator.titleFor(level)} · Seviye $level · $xp XP',
            textAlign: TextAlign.center, style: TextStyle(color: theme.colorScheme.secondary)),
        if ((user.bio ?? '').isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(user.bio!, textAlign: TextAlign.center, style: const TextStyle(fontStyle: FontStyle.italic)),
        ],
        if (!isMe) ...[const SizedBox(height: 12), _ActionsRow(user: user)],
        const SizedBox(height: 20),

        // İstatistik kartları
        Row(
          children: [
            _StatTile(label: 'Oyun', value: '$games'),
            _StatTile(label: 'Galibiyet', value: '$wins'),
            _StatTile(label: 'Oran', value: games == 0 ? '–' : '%${(wins * 100 / games).round()}'),
            _StatTile(label: 'MVP', value: '${stats?.mvpCount ?? 0}'),
          ],
        ),
        const SizedBox(height: 20),

        // Rol bazlı galibiyet grafiği (yatay çubuk)
        if ((stats?.winsByRole ?? const {}).isNotEmpty) ...[
          Text('Rollere göre galibiyet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          ..._roleBars(context, stats!.winsByRole, roles),
          const SizedBox(height: 20),
        ],

        if (showcase != null) ...[
          Text('Vitrin kartı', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Center(
            child: GestureDetector(
              onTap: () => context.push('/cards/${showcase.id}'),
              child: GameCardFace(card: showcase, width: 150),
            ),
          ),
          const SizedBox(height: 20),
        ],

        Text('Başarımlar (${earned.length}/${achievements.length})', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final a in achievements.values)
              Tooltip(
                message: a.description,
                child: Chip(
                  avatar: Text(earned.any((e) => e.achievementId == a.key) ? '🏅' : '🔒'),
                  label: Text(a.name),
                ),
              ),
          ],
        ),
      ],
    );
  }

  List<Widget> _roleBars(BuildContext context, Map<String, int> byRole, Map<String, String> names) {
    final maxV = byRole.values.fold<int>(1, (m, v) => v > m ? v : m);
    final scheme = Theme.of(context).colorScheme;
    final entries = byRole.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return [
      for (final e in entries)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              SizedBox(width: 110, child: Text(names[e.key] ?? e.key, overflow: TextOverflow.ellipsis)),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: e.value / maxV,
                    minHeight: 14,
                    color: e.key.contains('vampire') ? scheme.primary : scheme.secondary,
                    backgroundColor: scheme.surfaceContainerHighest,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text('${e.value}'),
            ],
          ),
        ),
    ];
  }
}

/// Profil için rol anahtarı → ad
final gameRolesByKeyProviderForProfile = Provider<Map<String, String>>((ref) {
  final roles = ref.watch(gameRolesProvider).value ?? const <GameRole>[];
  return {for (final r in roles) r.key: r.name};
});

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              children: [
                Text(value, style: Theme.of(context).textTheme.titleLarge),
                Text(label, style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
          ),
        ),
      );
}

class _ActionsRow extends ConsumerWidget {
  const _ActionsRow({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider).value;
    final friendships = ref.watch(friendshipsProvider).value ?? const <Friendship>[];
    if (me == null) return const SizedBox.shrink();
    final f = friendships.where((f) => f.userIds.contains(user.uid)).firstOrNull;
    final label = switch (f?.status) {
      FriendshipStatus.accepted => 'Arkadaşsınız ✅',
      FriendshipStatus.pending => 'İstek gönderildi',
      _ => 'Arkadaş ekle',
    };
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FilledButton.icon(
          onPressed: f != null
              ? null
              : () async {
                  try {
                    await ref.read(socialRepositoryProvider).sendFriendRequest(fromUid: me.uid, toUid: user.uid);
                  } on AppException catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
                    }
                  }
                },
          icon: const Icon(Icons.person_add_alt_1_rounded),
          label: Text(label),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: () => showReportSheet(context, target: user),
          icon: const Icon(Icons.flag_outlined),
          label: const Text('Şikâyet et'),
        ),
      ],
    );
  }
}
