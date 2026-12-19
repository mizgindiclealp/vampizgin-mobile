import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/router/app_routes.dart';
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/game_providers.dart';
import '../../repositories/game_repository.dart';
import '../../widgets/state_views/error_view.dart';
import '../../widgets/state_views/loading_view.dart';
import 'widgets/phase_countdown.dart';
import 'widgets/player_grid.dart';
import 'widgets/vampire_chat.dart';

/// S10 Gece · S11 Mizgin Sabahı · S12 Gündüz & Oylama (tek rota, faza göre görünüm)
/// docs/modules/game-engine.md §3, docs/05 §5. Ölü oyuncular izleyici modunda (FR-GAME-08).
class GameScreen extends ConsumerWidget {
  const GameScreen({super.key, required this.gameId});

  final String gameId;

  Future<bool> _confirmExit(BuildContext context) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Oyundan çıkılsın mı?'),
          content: const Text('Oyun devam eder; ana sayfadan geri dönebilirsin.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Kal')),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Çık')),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameAsync = ref.watch(gameProvider(gameId));
    final me = ref.watch(currentUserProvider).value;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmExit(context) && context.mounted) context.go(AppRoute.home.path);
      },
      child: gameAsync.when(
        loading: () => const Scaffold(body: LoadingView()),
        error: (e, _) => Scaffold(body: ErrorView(onRetry: () => ref.invalidate(gameProvider(gameId)))),
        data: (game) {
          if (game == null || me == null) return const Scaffold(body: ErrorView(message: 'Oyun bulunamadı.'));
          final isNight = game.phase == GamePhase.night;
          final scheme = Theme.of(context).colorScheme;
          return Scaffold(
            backgroundColor: isNight ? const Color(0xFF07060A) : null,
            appBar: AppBar(
              backgroundColor: isNight ? const Color(0xFF07060A) : null,
              title: Text('${_phaseTitle(game.phase)} · Gün ${game.dayNumber}'),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(child: PhaseCountdown(endsAt: game.phaseEndsAt)),
                ),
              ],
            ),
            floatingActionButton: VampireChatButton(game: game),
            body: Column(
              children: [
                if (game.status == GameStatus.paused)
                  Container(
                    width: double.infinity,
                    color: scheme.secondary.withValues(alpha: 0.2),
                    padding: const EdgeInsets.all(8),
                    child: const Text('⏸ Anlatıcı oyunu duraklattı', textAlign: TextAlign.center),
                  ),
                if (!game.aliveIds.contains(me.uid) && game.playerIds.contains(me.uid))
                  Container(
                    width: double.infinity,
                    color: scheme.error.withValues(alpha: 0.15),
                    padding: const EdgeInsets.all(8),
                    child: const Text('👻 Öldün. Artık sessizce izliyorsun.', textAlign: TextAlign.center),
                  ),
                Expanded(child: _PhaseBody(game: game, myUid: me.uid)),
              ],
            ),
          );
        },
      ),
    );
  }

  static String _phaseTitle(GamePhase p) => switch (p) {
        GamePhase.roleReveal => 'Roller dağıtıldı',
        GamePhase.night => 'Gece',
        GamePhase.morning => 'Sabah',
        GamePhase.day => 'Gündüz',
        GamePhase.voting => 'Oylama',
        GamePhase.mvpVoting || GamePhase.finished => 'Oyun bitti',
      };
}

class _PhaseBody extends ConsumerWidget {
  const _PhaseBody({required this.game, required this.myUid});

  final Game game;
  final String myUid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (game.status == GameStatus.abandoned) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Anlatıcı oyunu iptal etti.'),
            const SizedBox(height: 16),
            FilledButton(onPressed: () => context.go(AppRoute.home.path), child: const Text('Ana sayfa')),
          ],
        ),
      );
    }
    return switch (game.phase) {
      GamePhase.roleReveal => _Waiting(
          gameId: game.id,
          text: 'Herkes rolüne bakıyor… Anlatıcı geceyi başlatınca gözlerini kapat.',
        ),
      GamePhase.night => _NightView(game: game, myUid: myUid),
      GamePhase.morning => _MorningView(game: game, myUid: myUid),
      GamePhase.day => _DayView(game: game),
      GamePhase.voting => _VotingView(game: game, myUid: myUid),
      GamePhase.mvpVoting || GamePhase.finished => _GameOverView(game: game),
    };
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting({required this.gameId, required this.text});

  final String gameId;
  final String text;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🕯️', style: TextStyle(fontSize: 56)),
              const SizedBox(height: 16),
              Text(text, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => context.push('/game/$gameId/role'),
                child: const Text('Rolüme tekrar bak'),
              ),
            ],
          ),
        ),
      );
}

// ───────────────────────────── GECE (S10) ─────────────────────────────

class _NightView extends ConsumerStatefulWidget {
  const _NightView({required this.game, required this.myUid});

  final Game game;
  final String myUid;

  @override
  ConsumerState<_NightView> createState() => _NightViewState();
}

class _NightViewState extends ConsumerState<_NightView> {
  final _note = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit(NightActionType type, String targetId) async {
    setState(() => _sending = true);
    try {
      await ref.read(gameRepositoryProvider).submitNightAction(
            widget.game.id,
            NightAction(
              id: '',
              dayNumber: widget.game.dayNumber,
              actorId: widget.myUid,
              actionType: type,
              targetId: targetId,
              text: type == NightActionType.heraldNote ? _note.text.trim() : null,
            ),
          );
    } on AppException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    final secret = ref.watch(mySecretProvider(g.id)).value;
    final roles = ref.watch(gameRolesByKeyProvider);
    final players = ref.watch(gamePlayersProvider(g.id)).value ?? const <GamePlayer>[];
    final mine = ref.watch(myNightActionProvider((gameId: g.id, day: g.dayNumber))).value;
    final theme = Theme.of(context);
    final alive = g.aliveIds.contains(widget.myUid);
    final realRole = roles[secret?.gameRoleId];
    final shownRole = roles[secret?.displayRoleId];
    final action = realRole?.nightAction;
    final usesLeft = secret?.actionUsesLeft;

    final header = Column(
      children: [
        const Text('🌙', style: TextStyle(fontSize: 56)),
        const SizedBox(height: 8),
        Text('Köy uyuyor…', style: theme.textTheme.headlineSmall),
      ],
    );

    if (!alive || secret == null || action == null || (usesLeft != null && usesLeft <= 0)) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          header,
          const SizedBox(height: 16),
          Text(
            alive ? 'Gözlerini kapat ve sabahı bekle. Bu gece yapacak bir şeyin yok.' : 'Ölüler gecenin sırrını izler.',
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    // Hedef havuzu (07 §3)
    bool canTarget(GamePlayer p) => switch (action) {
          NightActionType.bite => p.isAlive && p.uid != widget.myUid && !secret.allies.contains(p.uid),
          NightActionType.protect =>
            p.isAlive && p.uid != secret.doctorLastProtectedId && !(p.uid == widget.myUid && secret.doctorSelfProtectUsed),
          NightActionType.dig => !p.isAlive,
          _ => p.isAlive && p.uid != widget.myUid,
        };
    final verb = switch (action) {
      NightActionType.bite => 'Bu gece kimi ısıracaksınız?',
      NightActionType.protect => 'Bu gece kimi koruyacaksın?',
      NightActionType.inspect => 'Kimin takımını öğrenmek istiyorsun?',
      NightActionType.dig => 'Kimin mezarını kazacaksın?',
      NightActionType.heraldNote => 'Gazeteye kimi ihbar edeceksin? (Tek hakkın var)',
      NightActionType.hunterShot => '',
    };
    final names = {for (final p in players) p.uid: p.displayName};

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        header,
        const SizedBox(height: 8),
        Text('${shownRole?.name ?? ''} olarak', textAlign: TextAlign.center, style: theme.textTheme.labelLarge),
        Text(verb, textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        if (action == NightActionType.heraldNote)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
              controller: _note,
              maxLength: 200,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'İmzasız notun',
                hintText: 'Değirmenin orada birini gördüm…',
                border: OutlineInputBorder(),
              ),
            ),
          ),
        if (action == NightActionType.dig && !players.any((p) => !p.isAlive))
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Henüz kazılacak bir mezar yok.', textAlign: TextAlign.center),
          )
        else
          PlayerGrid(
            players: players,
            selectedId: mine?.targetId,
            enabled: canTarget,
            onTap: _sending
                ? null
                : (p) {
                    if (action == NightActionType.heraldNote && _note.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(const SnackBar(content: Text('Önce notunu yaz.')));
                      return;
                    }
                    _submit(action, p.uid);
                  },
          ),
        const SizedBox(height: 12),
        if (mine != null)
          Text('Seçimin: ${names[mine.targetId] ?? '?'} ✅ (gece bitene kadar değiştirebilirsin)',
              textAlign: TextAlign.center),
      ],
    );
  }
}

// ───────────────────────────── SABAH – MİZGİN GAZETESİ (S11) ─────────────────────────────

class _MorningView extends ConsumerWidget {
  const _MorningView({required this.game, required this.myUid});

  final Game game;
  final String myUid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(gameEventsProvider(game.id)).value ?? const <GameEvent>[];
    final secret = ref.watch(mySecretProvider(game.id)).value;
    final players = ref.watch(gamePlayersProvider(game.id)).value ?? const <GamePlayer>[];
    final roles = ref.watch(gameRolesByKeyProvider);
    final names = {for (final p in players) p.uid: p.displayName};
    final today = events.where((e) => e.dayNumber == game.dayNumber).toList();
    final mizgin = today.where((e) => e.type == GameEventType.mizgin).lastOrNull;
    final herald = today.where((e) => e.type == GameEventType.heraldNote).lastOrNull;
    final shots = today.where((e) => e.type == GameEventType.hunterShot);
    final private = (secret?.privateResults ?? const []).where((r) => r['day'] == game.dayNumber);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Newspaper(day: game.dayNumber, text: mizgin?.text ?? 'Gazete basılıyor…'),
        if (herald != null) ...[const SizedBox(height: 12), _NoteBox(text: herald.text)],
        for (final s in shots) ...[const SizedBox(height: 12), _NoteBox(text: s.text)],
        for (final r in private) ...[
          const SizedBox(height: 12),
          Card(
            color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.15),
            child: ListTile(
              leading: const Icon(Icons.visibility_rounded),
              title: const Text('Yalnızca senin için'),
              subtitle: Text(_privateText(r, names, roles)),
            ),
          ),
        ],
        const SizedBox(height: 16),
        const Text('Anlatıcı gündüzü başlatınca tartışma başlayacak.', textAlign: TextAlign.center),
      ],
    );
  }

  static String _privateText(Map<String, dynamic> r, Map<String, String> names, Map<String, GameRole> roles) {
    final who = names[r['targetId']] ?? '?';
    return switch (r['type']) {
      'inspect' => r['result'] == 'vampire' ? '$who bir VAMPİR! 🧛' : '$who köy takımından görünüyor.',
      'dig' => '$who\'in mezarından çıkan gerçek: ${roles[r['result']]?.name ?? r['result']}',
      _ => '',
    };
  }
}

class _Newspaper extends StatelessWidget {
  const _Newspaper({required this.day, required this.text});

  final int day;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFEDE3CF),
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [BoxShadow(blurRadius: 12, color: Colors.black54)],
      ),
      child: DefaultTextStyle(
        style: const TextStyle(color: Color(0xFF2A2118)),
        child: Column(
          children: [
            Text('VAMPİZGİN GAZETESİ',
                style: theme.textTheme.headlineSmall?.copyWith(color: const Color(0xFF2A2118), fontWeight: FontWeight.w800)),
            Text('Gün $day · Mizgin olsun!', style: const TextStyle(fontStyle: FontStyle.italic)),
            const Divider(color: Color(0xFF2A2118), thickness: 2),
            Text(
              text,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: const Color(0xFF2A2118),
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoteBox extends StatelessWidget {
  const _NoteBox({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).colorScheme.secondary),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(text, style: const TextStyle(fontStyle: FontStyle.italic)),
      );
}

// ───────────────────────────── GÜNDÜZ (S12) ─────────────────────────────

class _DayView extends ConsumerWidget {
  const _DayView({required this.game});

  final Game game;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final players = ref.watch(gamePlayersProvider(game.id)).value ?? const <GamePlayer>[];
    final roles = ref.watch(gameRolesByKeyProvider);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('☀️', style: TextStyle(fontSize: 48), textAlign: TextAlign.center),
        Text('Tartışma zamanı! Kim şüpheli?', textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        PlayerGrid(
          players: players,
          labels: {
            for (final p in players)
              if (p.revealedRoleId != null) p.uid: roles[p.revealedRoleId]?.name ?? p.revealedRoleId!,
          },
        ),
      ],
    );
  }
}

// ───────────────────────────── OYLAMA (S12) ─────────────────────────────

class _VotingView extends ConsumerWidget {
  const _VotingView({required this.game, required this.myUid});

  final Game game;
  final String myUid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final players = ref.watch(gamePlayersProvider(game.id)).value ?? const <GamePlayer>[];
    final events = ref.watch(gameEventsProvider(game.id)).value ?? const <GameEvent>[];
    final myVote = ref.watch(myVoteProvider((gameId: game.id, day: game.dayNumber)));
    final names = {for (final p in players) p.uid: p.displayName};
    final result = events
        .where((e) => e.type == GameEventType.voteResult && e.dayNumber == game.dayNumber)
        .lastOrNull;
    final alive = game.aliveIds.contains(myUid);

    if (result != null) {
      final tally = Map<String, dynamic>.from(result.data['tally'] as Map? ?? const {});
      final shots = events.where((e) => e.type == GameEventType.hunterShot && e.dayNumber == game.dayNumber);
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _NoteBox(text: result.text),
          for (final s in shots) ...[const SizedBox(height: 12), _NoteBox(text: s.text)],
          const SizedBox(height: 16),
          for (final e in tally.entries.toList()..sort((a, b) => (b.value as num).compareTo(a.value as num)))
            ListTile(
              title: Text(names[e.key] ?? e.key),
              trailing: Text('${e.value} oy'),
            ),
          const SizedBox(height: 8),
          const Text('Anlatıcı yeni geceyi başlatacak…', textAlign: TextAlign.center),
        ],
      );
    }

    Future<void> vote(String? target) async {
      try {
        await ref.read(gameRepositoryProvider).submitVote(
              game.id,
              Vote(id: '', dayNumber: game.dayNumber, voterId: myUid, targetId: target),
            );
      } on AppException catch (e) {
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }

    final current = myVote.value;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(alive ? 'Kimi köyden sürmek istiyorsun?' : 'Ölüler oy veremez.',
            textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        PlayerGrid(
          players: players,
          selectedId: current?.targetId,
          enabled: (p) => alive && p.isAlive && p.uid != myUid,
          onTap: alive ? (p) => vote(p.uid) : null,
        ),
        const SizedBox(height: 12),
        if (alive)
          OutlinedButton(onPressed: () => vote(null), child: const Text('Pas geç')),
        if (current != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              current.targetId == null ? 'Pas geçtin ✅' : 'Oyun alındı: ${names[current.targetId]} ✅',
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }
}

// ───────────────────────────── OYUN SONU ─────────────────────────────

class _GameOverView extends ConsumerWidget {
  const _GameOverView({required this.game});

  final Game game;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(gameEventsProvider(game.id)).value ?? const <GameEvent>[];
    final players = ref.watch(gamePlayersProvider(game.id)).value ?? const <GamePlayer>[];
    final roles = ref.watch(gameRolesByKeyProvider);
    final over = events.where((e) => e.type == GameEventType.gameOver).lastOrNull;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Newspaper(day: game.dayNumber, text: over?.text ?? 'Oyun bitti.'),
        const SizedBox(height: 16),
        Text('Roller açıklandı', style: Theme.of(context).textTheme.titleMedium),
        PlayerGrid(
          players: players,
          labels: {for (final p in players) p.uid: roles[p.revealedRoleId]?.name ?? '?'},
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => context.pushReplacement('/game/${game.id}/result'),
          child: const Text('Sonuçlar ve ödüller'),
        ),
      ],
    );
  }
}
