import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/game_providers.dart';
import '../../providers/social_providers.dart';
import '../../widgets/state_views/empty_view.dart';
import '../../widgets/state_views/error_view.dart';
import '../../widgets/state_views/loading_view.dart';
import '../game/widgets/player_grid.dart';

String _date(DateTime? d) => d == null
    ? ''
    : '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year} '
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// Oyuncunun o oyunu kazanıp kazanmadığı (rol takımı ↔ kazanan)
bool? _didWin(Game g, GamePlayer? me, Map<String, GameRole> roles) {
  final role = roles[me?.revealedRoleId];
  if (role == null || g.winnerTeam == null) return null;
  return switch (g.winnerTeam!) {
    WinnerTeam.jester => role.team == Team.neutral && me?.deathCause == DeathCause.voted,
    WinnerTeam.village => role.team == Team.village,
    WinnerTeam.vampire => role.team == Team.vampire,
  };
}

/// S20 – Oyun Geçmişi. FR-SOCIAL-03
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historyProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Oyun Geçmişi')),
      body: history.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(onRetry: () => ref.invalidate(historyProvider)),
        data: (games) => games.isEmpty
            ? const EmptyView(icon: Icons.history_rounded, title: 'Henüz bir gece geçirmedin 🌙')
            : RefreshIndicator(
                onRefresh: () async => ref.invalidate(historyProvider),
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: games.length,
                  itemBuilder: (_, i) => _HistoryTile(game: games[i]),
                ),
              ),
      ),
    );
  }
}

class _HistoryTile extends ConsumerWidget {
  const _HistoryTile({required this.game});

  final Game game;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(currentUserProvider).value?.uid;
    final players = ref.watch(gamePlayersProvider(game.id)).value ?? const <GamePlayer>[];
    final roles = ref.watch(gameRolesByKeyProvider);
    final me = players.where((p) => p.uid == uid).firstOrNull;
    final won = _didWin(game, me, roles);
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: (won ?? false) ? scheme.secondary : scheme.surfaceContainerHighest,
          child: Text(won == null ? '…' : (won ? '🏆' : '🕯️')),
        ),
        title: Text(roles[me?.revealedRoleId]?.name ?? 'Rol yükleniyor…'),
        subtitle: Text('${_date(game.finishedAt)} · ${game.playerIds.length} oyuncu · ${game.dayNumber} gün'),
        trailing: Text(won == null ? '' : (won ? 'Kazandı' : 'Kaybetti'),
            style: TextStyle(color: (won ?? false) ? scheme.secondary : scheme.onSurfaceVariant)),
        onTap: () => context.push('/history/${game.id}'),
      ),
    );
  }
}

/// S21 – Oyun Geçmişi Detay: oyuncular, roller, olay zaman çizelgesi, MVP
class HistoryDetailScreen extends ConsumerWidget {
  const HistoryDetailScreen({super.key, required this.gameId});

  final String gameId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider(gameId)).value;
    final players = ref.watch(gamePlayersProvider(gameId)).value ?? const <GamePlayer>[];
    final events = ref.watch(gameEventsProvider(gameId)).value ?? const <GameEvent>[];
    final roles = ref.watch(gameRolesByKeyProvider);
    if (game == null) return const Scaffold(body: LoadingView());
    final theme = Theme.of(context);
    final timeline = events.where((e) => e.text.isNotEmpty && e.data['rewards'] == null).toList();

    return Scaffold(
      appBar: AppBar(title: Text('Oyun · ${_date(game.finishedAt)}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PlayerGrid(
            players: players,
            labels: {for (final p in players) p.uid: roles[p.revealedRoleId]?.name ?? '?'},
            badges: {for (final id in game.mvpIds) id: '⭐'},
          ),
          const Divider(height: 32),
          Text('Gece gece neler oldu', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final e in timeline)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(radius: 16, child: Text('${e.dayNumber}', style: const TextStyle(fontSize: 12))),
              title: Text(e.text),
              subtitle: Text(switch (e.type) {
                GameEventType.gameStarted => 'Başlangıç',
                GameEventType.mizgin => 'Mizgin Gazetesi',
                GameEventType.heraldNote => 'Okur İhbarı',
                GameEventType.voteResult => 'Oylama',
                GameEventType.hunterShot => 'Avcı',
                GameEventType.gameOver => 'Oyun sonu',
                _ => '',
              }),
            ),
        ],
      ),
    );
  }
}

/// S22 – Liderlik Tablosu. FR-SOCIAL-04 (spectator dâhil herkes görebilir)
class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key, this.leading});

  final Widget? leading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          leading: leading,
          title: const Text('Liderlik'),
          bottom: const TabBar(tabs: [Tab(text: 'Sezon'), Tab(text: 'Tüm Zamanlar'), Tab(text: 'Galibiyet')]),
        ),
        body: const TabBarView(
          children: [_Board(orderBy: 'seasonXp'), _Board(orderBy: 'xp'), _Board(orderBy: 'wins')],
        ),
      ),
    );
  }
}

class _Board extends ConsumerWidget {
  const _Board({required this.orderBy});

  final String orderBy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final board = ref.watch(leaderboardProvider(orderBy));
    final myUid = ref.watch(currentUserProvider).value?.uid;
    final theme = Theme.of(context);
    const medals = ['🥇', '🥈', '🥉'];
    return board.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorView(onRetry: () => ref.invalidate(leaderboardProvider(orderBy))),
      data: (list) {
        if (list.isEmpty) return const EmptyView(icon: Icons.emoji_events_outlined, title: 'Henüz sıralama yok');
        final myIndex = list.indexWhere((s) => s.uid == myUid);
        int value(UserStats s) => switch (orderBy) { 'seasonXp' => s.seasonXp, 'wins' => s.wins, _ => s.xp };
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(leaderboardProvider(orderBy)),
          child: ListView.builder(
            itemCount: list.length + 1,
            itemBuilder: (context, i) {
              if (i == 0) {
                return Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(myIndex < 0 ? 'Sen henüz ilk 50\'de değilsin' : 'Sen: #${myIndex + 1}',
                      textAlign: TextAlign.center, style: theme.textTheme.titleSmall),
                );
              }
              final s = list[i - 1];
              final rank = i - 1;
              return ListTile(
                tileColor: s.uid == myUid ? theme.colorScheme.primary.withValues(alpha: 0.12) : null,
                leading: SizedBox(
                  width: 40,
                  child: Center(child: Text(rank < 3 ? medals[rank] : '${rank + 1}', style: const TextStyle(fontSize: 20))),
                ),
                title: Text(s.displayName),
                subtitle: Text('${s.title} · Seviye ${s.level}'),
                trailing: Text('${value(s)} ${orderBy == 'wins' ? 'galibiyet' : 'XP'}'),
                onTap: () => context.push('/profile/${s.uid}'),
              );
            },
          ),
        );
      },
    );
  }
}
