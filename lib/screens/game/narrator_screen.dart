import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/router/app_routes.dart';
import '../../game_engine/game_engine.dart' as eng;
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/game_providers.dart';
import '../../repositories/narrator_repository.dart';
import '../../widgets/common/avatar_circle.dart';
import '../../widgets/state_views/loading_view.dart';
import 'widgets/game_chat.dart';
import 'widgets/newspaper.dart';
import 'widgets/phase_countdown.dart';

/// S13 – Anlatıcı Paneli – docs/modules/game-engine.md §4, docs/05 §5
/// Anlatıcı tüm gerçek rolleri görür, fazları ilerletir; her çözüm önce önizlenir, sonra onaylanır.
class NarratorScreen extends ConsumerStatefulWidget {
  const NarratorScreen({super.key, required this.gameId});

  final String gameId;

  @override
  ConsumerState<NarratorScreen> createState() => _NarratorScreenState();
}

class _NarratorScreenState extends ConsumerState<NarratorScreen> {
  bool _busy = false;

  NarratorRepository get _repo => ref.read(narratorRepositoryProvider);

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on AppException catch (e) {
      if (mounted) _snack(e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _confirm(String title, String body, {String ok = 'Onayla'}) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(child: Text(body)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Vazgeç')),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(ok)),
          ],
        ),
      ) ??
      false;

  Future<String?> _pick(String title, List<GamePlayer> options) => showDialog<String>(
        context: context,
        builder: (c) => SimpleDialog(
          title: Text(title),
          children: [
            for (final p in options)
              SimpleDialogOption(onPressed: () => Navigator.pop(c, p.uid), child: Text(p.displayName)),
          ],
        ),
      );

  void _announceWinner(eng.Winner? w) {
    if (w == null) return;
    _snack(switch (w) {
      eng.Winner.village => '☀️ Köy kazandı!',
      eng.Winner.vampire => '🌑 Vampirler kazandı!',
      eng.Winner.jester => '🃏 Köy Delisi kazandı!',
    });
  }

  // ───────────── Gece çözümü (önizleme → onay) ─────────────
  Future<void> _resolveNight(GameSnapshot s, List<NightAction> actions) async {
    var preview = _repo.previewNight(s, actions);
    if (preview.needsNarratorDecision) {
      final choice = await _pick(
        'Vampir oyları eşit – kim ölsün?',
        s.players.where((p) => preview.tieCandidates.contains(p.uid)).toList(),
      );
      if (choice == null) return;
      preview = _repo.previewNight(s, actions, narratorChoice: choice);
    }
    final n = s.names;
    final roleName = {for (final e in s.secretsById.entries) e.key: s.roles[e.value.gameRoleId]?.name ?? '?'};
    final lines = <String>[
      if (preview.victimId != null) '💀 ${n[preview.victimId]} (${roleName[preview.victimId]}) ölecek.',
      if (preview.savedId != null) '🧄 ${n[preview.savedId]} ısırıldı ama Doktor kurtardı.',
      if (preview.victimId == null && preview.savedId == null) '🌙 Bu gece kimse ölmeyecek.',
      for (final e in preview.privateResults.entries)
        '👁 ${n[e.key]} → ${n[e.value.targetId]}: ${e.value.result == 'vampire' ? 'Vampir' : e.value.result == 'village' ? 'Köy' : s.roles[e.value.result]?.name ?? e.value.result}',
      if (preview.heraldNote case final h?) '📜 Okur ihbarı (${n[h.targetId]}): "${h.text}"',
    ];
    if (!await _confirm('Gecenin sonucu', lines.join('\n\n'), ok: 'Sabahı getir')) return;
    await _run(() async => _announceWinner(await _repo.commitNight(s, preview, actions)));
  }

  // ───────────── Oylama çözümü ─────────────
  Future<void> _resolveVotes(GameSnapshot s, List<Vote> votes) async {
    final r = _repo.previewVotes(s, votes);
    final n = s.names;
    final tally = (r.weightedTally.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
        .map((e) => '${n[e.key]}: ${e.value}')
        .join('\n');
    final head = r.eliminatedId != null
        ? '⚖️ ${n[r.eliminatedId]} köyden sürülecek.'
        : r.isTie
            ? '⚖️ Eşitlik – kimse sürülmeyecek.'
            : '⚖️ Kimse oy almadı.';
    if (!await _confirm('Oylama sonucu', '$head\n\n$tally', ok: 'Kararı açıkla')) return;
    await _run(() async => _announceWinner(await _repo.commitVotes(s, r)));
  }

  Future<void> _hunter(GameSnapshot s, String hunterId) async {
    final target = await _pick(
      '🔫 ${s.names[hunterId]} kimi vuruyor?',
      s.players.where((p) => p.isAlive && p.uid != hunterId).toList(),
    );
    if (target == null) return;
    await _run(() async => _announceWinner(await _repo.applyHunterShot(s, hunterId, target)));
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(gameSnapshotProvider(widget.gameId));
    if (s == null) return const Scaffold(body: LoadingView(message: 'Anlatıcı paneli hazırlanıyor…'));
    final g = s.game;
    final key = (gameId: g.id, day: g.dayNumber);
    final actions = ref.watch(nightActionsProvider(key)).value ?? const <NightAction>[];
    final votes = ref.watch(votesProvider(key)).value ?? const <Vote>[];
    final isAdmin = ref.watch(currentUserProvider).value?.role == SystemRole.admin;
    final hasBots = s.players.any((p) => p.uid.startsWith('bot_'));
    final theme = Theme.of(context);
    final pendingHunter = s.pendingHunterId;
    final finished = g.phase == GamePhase.mvpVoting || g.phase == GamePhase.finished || g.status == GameStatus.abandoned;

    // Kimin bu fazda hamlesi var?
    final acted = {for (final a in actions) a.actorId: a};
    final voted = {for (final v in votes) v.voterId: v};

    return Scaffold(
      appBar: AppBar(
        title: Text('Anlatıcı · Gün ${g.dayNumber}'),
        actions: [
          GameChatActions(game: g, isNarrator: true),
          Center(child: PhaseCountdown(endsAt: g.phaseEndsAt)),
          PopupMenuButton<String>(
            onSelected: (v) async {
              switch (v) {
                case 'pause':
                  await _run(() => _repo.setPaused(g, g.status != GameStatus.paused));
                case 'abandon':
                  if (await _confirm('Oyunu iptal et', 'Oyun bitecek, ödül dağıtılmayacak ve oda yeniden açılacak.',
                      ok: 'İptal et')) {
                    await _run(() => _repo.abandon(g));
                    if (context.mounted) context.go(AppRoute.home.path);
                  }
                case 'home':
                  context.go(AppRoute.home.path);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'pause', child: Text(g.status == GameStatus.paused ? 'Devam et' : 'Duraklat')),
              const PopupMenuItem(value: 'abandon', child: Text('Oyunu iptal et')),
              const PopupMenuItem(value: 'home', child: Text('Ana sayfaya dön')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: theme.colorScheme.primary.withValues(alpha: 0.15),
            child: ListTile(
              leading: const Icon(Icons.auto_stories_rounded),
              title: Text(_phaseText(g, s)),
              subtitle: Text(g.status == GameStatus.paused ? '⏸ Duraklatıldı' : 'Durum: ${g.status.value}'),
            ),
          ),
          const SizedBox(height: 8),

          // ── Mizgin Gazetesi: anlatıcı köye yüksek sesle okur ──
          ..._todayNews(s),

          // ── Oyuncular ve gerçek rolleri ──
          for (final p in s.players)
            ListTile(
              dense: true,
              leading: Opacity(opacity: p.isAlive ? 1 : 0.4, child: AvatarCircle(avatarId: p.avatarId, size: 36)),
              title: Text(p.displayName + (p.isAlive ? '' : ' ✖')),
              subtitle: Text(s.roles[s.secretsById[p.uid]?.gameRoleId]?.name ?? '?',
                  style: TextStyle(
                      color: s.secretsById[p.uid]?.team == Team.vampire ? theme.colorScheme.primary : null)),
              trailing: switch (g.phase) {
                GamePhase.roleReveal => Icon(p.hasSeenRole ? Icons.visibility : Icons.visibility_off_outlined),
                GamePhase.night => acted[p.uid] == null
                    ? null
                    : Text('${_kindIcon(acted[p.uid]!.actionType)} ${s.names[acted[p.uid]!.targetId] ?? ''}'),
                GamePhase.voting => voted.containsKey(p.uid)
                    ? Text('🗳 ${s.names[voted[p.uid]!.targetId] ?? 'pas'}')
                    : null,
                _ => null,
              },
            ),
          const Divider(height: 32),

          // ── Faz kontrolleri ──
          if (!finished) ..._controls(s, actions, votes, pendingHunter, isAdmin && hasBots),
          if (finished) ...[
            Text(
              s.events.where((e) => e.type == GameEventType.gameOver).lastOrNull?.text ?? 'Oyun bitti.',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.pushReplacement('/game/${g.id}/result'),
              child: const Text('Sonuçlar ve ödüller'),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _controls(
    GameSnapshot s,
    List<NightAction> actions,
    List<Vote> votes,
    String? pendingHunter,
    bool botControls,
  ) {
    final g = s.game;
    Widget btn(String label, IconData icon, VoidCallback? onTap) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: FilledButton.icon(onPressed: _busy ? null : onTap, icon: Icon(icon), label: Text(label)),
        );
    Widget botBtn(String label, Future<int> Function() run) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: OutlinedButton.icon(
            onPressed: _busy
                ? null
                : () => _run(() async {
                      final n = await run();
                      if (mounted) _snack('$n bot hamlesini yaptı 🤖');
                    }),
            icon: const Icon(Icons.smart_toy_outlined),
            label: Text(label),
          ),
        );
    final hunterBtn = pendingHunter == null
        ? null
        : btn('🔫 Avcı atışı: ${s.names[pendingHunter]}', Icons.gps_fixed_rounded, () => _hunter(s, pendingHunter));

    switch (g.phase) {
      case GamePhase.roleReveal:
        final seen = s.players.where((p) => p.hasSeenRole).length;
        return [
          Text('$seen / ${s.players.length} oyuncu rolünü gördü', textAlign: TextAlign.center),
          const SizedBox(height: 8),
          btn('Geceyi Başlat', Icons.nightlight_round, () async {
            if (seen < s.players.length &&
                !await _confirm('Herkes görmedi', 'Yine de geceyi başlatmak istiyor musun?')) {
              return;
            }
            await _run(() => _repo.startNight(g));
          }),
        ];
      case GamePhase.night:
        final needed = s.enginePlayers.where((p) =>
            p.alive && p.role.action != null && (p.actionUsesLeft ?? 1) > 0 &&
            (p.role.action != eng.ActionKind.dig || s.players.any((x) => !x.isAlive)));
        final done = needed.where((p) => actions.any((a) => a.actorId == p.id)).length;
        return [
          Text('Gece aksiyonları: $done / ${needed.length}', textAlign: TextAlign.center),
          const SizedBox(height: 8),
          if (botControls) botBtn('Botlar gece hamlesini yapsın', () => _repo.botNightMoves(s, actions)),
          btn('Geceyi Çöz', Icons.wb_twilight_rounded, () => _resolveNight(s, actions)),
        ];
      case GamePhase.morning:
        return [
          ?hunterBtn,
          btn('Gündüzü Başlat', Icons.wb_sunny_rounded, pendingHunter != null ? null : () => _run(() => _repo.startDay(g))),
        ];
      case GamePhase.day:
        return [btn('Oylamayı Başlat', Icons.how_to_vote_rounded, () => _run(() => _repo.startVoting(g)))];
      case GamePhase.voting:
        if (!s.votesResolvedToday) {
          return [
            Text('Oylar: ${votes.length} / ${g.aliveIds.length}', textAlign: TextAlign.center),
            const SizedBox(height: 8),
            if (botControls) botBtn('Botlar oy versin', () => _repo.botVotes(s, votes)),
            btn('Oylamayı Bitir', Icons.gavel_rounded, () => _resolveVotes(s, votes)),
          ];
        }
        return [
          ?hunterBtn,
          btn('Yeni Geceyi Başlat', Icons.nightlight_round,
              pendingHunter != null ? null : () => _run(() => _repo.startNight(g))),
        ];
      case GamePhase.mvpVoting || GamePhase.finished:
        return const [];
    }
  }

  /// Bugünün haberleri: sabah gazetesi, okur ihbarı, Avcı atışı, oylama sonucu, oyun sonu.
  List<Widget> _todayNews(GameSnapshot s) {
    final today = s.events.where((e) => e.dayNumber == s.game.dayNumber).toList();
    final paper = today.where((e) => e.type == GameEventType.mizgin).lastOrNull;
    final notes = today.where((e) => const {
          GameEventType.heraldNote,
          GameEventType.hunterShot,
          GameEventType.voteResult,
          GameEventType.gameOver,
        }.contains(e.type));
    if (paper == null && notes.isEmpty) return const [];
    return [
      Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text('📢 Köye oku', style: Theme.of(context).textTheme.titleSmall),
      ),
      if (paper != null) Newspaper(day: s.game.dayNumber, text: paper.text),
      for (final n in notes) Padding(padding: const EdgeInsets.only(top: 8), child: NoteBox(text: n.text)),
      const SizedBox(height: 16),
    ];
  }

  static String _kindIcon(NightActionType t) => switch (t) {
        NightActionType.bite => '🧛',
        NightActionType.protect => '🧄',
        NightActionType.inspect => '👁',
        NightActionType.dig => '⚰️',
        NightActionType.heraldNote => '📜',
        NightActionType.hunterShot => '🔫',
      };

  static String _phaseText(Game g, GameSnapshot s) => switch (g.phase) {
        GamePhase.roleReveal => 'Roller dağıtıldı – oyuncular kartlarına bakıyor',
        GamePhase.night => '🌙 Gece – aksiyonlar bekleniyor',
        GamePhase.morning => '🗞 Sabah – Mizgin gazetesi yayında',
        GamePhase.day => '☀️ Gündüz – tartışma',
        GamePhase.voting => s.votesResolvedToday ? '⚖️ Oylama sonuçlandı' : '🗳 Oylama sürüyor',
        GamePhase.mvpVoting || GamePhase.finished => '🏁 Oyun bitti',
      };
}
