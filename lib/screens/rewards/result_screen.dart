import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/router/app_routes.dart';
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/card_providers.dart';
import '../../providers/game_providers.dart';
import '../../repositories/game_repository.dart';
import '../../repositories/narrator_repository.dart';
import '../../widgets/state_views/loading_view.dart';
import '../game/widgets/newspaper.dart';
import '../game/widgets/player_grid.dart';

/// S14 – Oyun Sonu ve MVP. FR-REWARD-01, FR-REWARD-02 – docs/modules/card-rewards.md §3
class ResultScreen extends ConsumerStatefulWidget {
  const ResultScreen({super.key, required this.gameId});

  final String gameId;

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on AppException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameProvider(widget.gameId)).value;
    final me = ref.watch(currentUserProvider).value;
    final players = ref.watch(gamePlayersProvider(widget.gameId)).value ?? const <GamePlayer>[];
    final events = ref.watch(gameEventsProvider(widget.gameId)).value ?? const <GameEvent>[];
    final roles = ref.watch(gameRolesByKeyProvider);
    final theme = Theme.of(context);
    if (game == null || me == null) return const Scaffold(body: LoadingView());

    final isNarrator = game.narratorId == me.uid;
    final isPlayer = game.playerIds.contains(me.uid);
    final names = {for (final p in players) p.uid: p.displayName};
    final overs = events.where((e) => e.type == GameEventType.gameOver).toList();
    final rewardEvent = overs.where((e) => e.data['rewards'] != null).lastOrNull;
    final overText = overs.where((e) => e.data['rewards'] == null).lastOrNull?.text ?? 'Oyun bitti.';
    final rewards = Map<String, dynamic>.from(rewardEvent?.data['rewards'] as Map? ?? const {});
    final mine = Map<String, dynamic>.from(rewards[me.uid] as Map? ?? const {});
    final myCards = [for (final c in (mine['cardIds'] as List?) ?? const []) c as String];
    final mvpIds = [for (final m in (rewardEvent?.data['mvpIds'] as List?) ?? const []) m as String];

    return Scaffold(
      appBar: AppBar(title: const Text('Oyun Sonu'), automaticallyImplyLeading: false),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            switch (game.winnerTeam) {
              WinnerTeam.village => '☀️ KÖY KAZANDI',
              WinnerTeam.vampire => '🌑 VAMPİRLER KAZANDI',
              WinnerTeam.jester => '🃏 KÖY DELİSİ KAZANDI',
              null => 'Oyun bitti',
            },
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(color: theme.colorScheme.secondary),
          ),
          const SizedBox(height: 12),
          Newspaper(day: game.dayNumber, text: overText),
          const SizedBox(height: 16),
          Text('Roller açıklandı', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          PlayerGrid(
            players: players,
            labels: {
              for (final p in players)
                p.uid: p.revealedRoleId == 'drunk'
                    ? 'Sarhoş Köylü 🍷'
                    : (roles[p.revealedRoleId]?.name ?? '?'),
            },
            badges: {for (final id in mvpIds) id: '⭐'},
          ),
          const Divider(height: 32),

          // ── MVP oylaması (FR-REWARD-02) ──
          if (rewardEvent == null && game.phase == GamePhase.mvpVoting) ...[
            if (isPlayer) _MvpVoting(game: game, players: players, myUid: me.uid),
            if (isNarrator) _NarratorRewards(game: game, busy: _busy, run: _run),
          ],

          // ── Ödüller dağıtıldı ──
          if (rewardEvent != null) ...[
            if (mvpIds.isNotEmpty)
              Text('⭐ Gecenin Yıldızı: ${mvpIds.map((id) => names[id] ?? id).join(', ')}',
                  textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            if (isPlayer) ...[
              Card(
                child: ListTile(
                  leading: Text(mine['isWinner'] == true ? '🏆' : '🕯️', style: const TextStyle(fontSize: 28)),
                  title: Text(mine['isWinner'] == true ? 'Kazandın!' : 'Bu gece kaybettin'),
                  subtitle: Text('+${mine['xp'] ?? 0} XP · ${myCards.length} kart'),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: myCards.isEmpty ? null : () => context.push('/game/${game.id}/rewards'),
                icon: const Icon(Icons.style_rounded),
                label: Text(myCards.isEmpty ? 'Bu gece kart çıkmadı' : 'Kartlarını aç (${myCards.length}) 🃏'),
              ),
            ],
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => context.go('/room/${game.roomId}'),
              icon: const Icon(Icons.meeting_room_outlined),
              label: const Text('Lobiye dön'),
            ),
            TextButton(onPressed: () => context.go(AppRoute.home.path), child: const Text('Ana sayfa')),
          ],
        ],
      ),
    );
  }
}

class _MvpVoting extends ConsumerWidget {
  const _MvpVoting({required this.game, required this.players, required this.myUid});

  final Game game;
  final List<GamePlayer> players;
  final String myUid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final my = ref.watch(myMvpVoteProvider(game.id)).value;
    final names = {for (final p in players) p.uid: p.displayName};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('⭐ Gecenin yıldızı kimdi?', textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
        const Text('En iyi blöfü yapan, köyü kurtaran ya da en çok güldüren…', textAlign: TextAlign.center),
        const SizedBox(height: 8),
        if (my != null)
          Text('Oyun: ${names[my.targetId]} ✅', textAlign: TextAlign.center)
        else
          PlayerGrid(
            players: [for (final p in players) if (p.uid != myUid) p],
            onTap: (p) async {
              try {
                await ref
                    .read(gameRepositoryProvider)
                    .submitMvpVote(game.id, MvpVote(voterId: myUid, targetId: p.uid));
              } on AppException catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
                }
              }
            },
          ),
        const SizedBox(height: 8),
        const Text('Anlatıcı ödülleri dağıtınca kartların açılacak.', textAlign: TextAlign.center),
      ],
    );
  }
}

class _NarratorRewards extends ConsumerWidget {
  const _NarratorRewards({required this.game, required this.busy, required this.run});

  final Game game;
  final bool busy;
  final Future<void> Function(Future<void> Function()) run;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(gameSnapshotProvider(game.id));
    final votes = ref.watch(mvpVotesProvider(game.id)).value ?? const <MvpVote>[];
    final isAdmin = ref.watch(currentUserProvider).value?.role == SystemRole.admin;
    final hasBots = game.playerIds.any((id) => id.startsWith('bot_'));
    final repo = ref.read(narratorRepositoryProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('MVP oyları: ${votes.length} / ${game.playerIds.length}', textAlign: TextAlign.center),
        const SizedBox(height: 8),
        if (isAdmin && hasBots && s != null)
          OutlinedButton.icon(
            onPressed: busy ? null : () => run(() async => repo.botMvpVotes(s, votes)),
            icon: const Icon(Icons.smart_toy_outlined),
            label: const Text('Botlar MVP oyu versin'),
          ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: busy || s == null ? null : () => run(() => repo.distributeRewards(s, votes)),
          icon: const Icon(Icons.card_giftcard_rounded),
          label: const Text('Ödülleri Dağıt 🃏'),
        ),
      ],
    );
  }
}
