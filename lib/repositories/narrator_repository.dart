import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_exception.dart';
import '../game_engine/game_engine.dart' as eng;
import '../models/models.dart';
import '../services/firestore_service.dart';
import '../services/reward_summary.dart';
import 'engine_mappers.dart';

/// Anlatıcının oyunu yönetmek için ihtiyaç duyduğu anlık görüntü.
class GameSnapshot {
  const GameSnapshot({
    required this.game,
    required this.players,
    required this.secrets,
    required this.roles,
    required this.events,
  });

  final Game game;
  final List<GamePlayer> players;
  final List<GameSecret> secrets;
  final Map<String, GameRole> roles;
  final List<GameEvent> events;

  Map<String, String> get names => {for (final p in players) p.uid: p.displayName};
  Map<String, GameSecret> get secretsById => {for (final s in secrets) s.uid: s};

  /// Motorun gördüğü oyuncular (gizli roller + canlılık + doktor/haberci durumu).
  List<eng.EnginePlayer> get enginePlayers => [
        for (final p in players)
          () {
            final s = secretsById[p.uid];
            final role = roles[s?.gameRoleId];
            final def = role != null
                ? toRoleDef(role)
                : eng.RoleDef(key: s?.gameRoleId ?? 'villager', side: toSide(s?.team ?? Team.village));
            return eng.EnginePlayer(
              id: p.uid,
              role: def,
              alive: p.isAlive,
              doctorLastProtectedId: s?.doctorLastProtectedId,
              doctorSelfProtectUsed: s?.doctorSelfProtectUsed ?? false,
              actionUsesLeft: s?.actionUsesLeft,
            );
          }(),
      ];

  /// Bu turun oylaması çözüldü mü? (vote_result olayı var mı)
  bool get votesResolvedToday => events.any(
        (e) => e.type == GameEventType.voteResult && e.dayNumber == game.dayNumber,
      );

  /// Ölmüş ve henüz atış yapmamış Avcı (07 §3). Hedefi anlatıcı panelden seçer.
  String? get pendingHunterId {
    for (final p in players) {
      final isHunter = secretsById[p.uid]?.gameRoleId == 'hunter';
      if (!isHunter || p.isAlive || p.diedOnDay != game.dayNumber) continue;
      if (p.deathCause == DeathCause.hunter || p.deathCause == DeathCause.left) continue;
      final shot = events.any((e) => e.type == GameEventType.hunterShot && e.data['hunterId'] == p.uid);
      if (!shot) return p.uid;
    }
    return null;
  }
}

/// Anlatıcı işlemleri – docs/modules/game-engine.md §4
/// Her faz geçişi TEK batch'tir (yarım geçiş olmaz). Kurallar motor (lib/game_engine) tarafından hesaplanır.
class NarratorRepository {
  NarratorRepository(this.fs);

  final FirestoreService fs;
  final _rng = Random.secure();
  static const _narrator = eng.MizginNarrator();

  DocumentReference<Map<String, dynamic>> _game(String id) => fs.games.doc(id);

  Timestamp _endsIn(int seconds) => Timestamp.fromDate(DateTime.now().add(Duration(seconds: seconds)));

  Map<String, dynamic> _event(int day, GamePhase phase, GameEventType type, String text,
          [Map<String, dynamic> data = const {}]) =>
      GameEvent(id: '', dayNumber: day, phase: phase, type: type, text: text, data: data).toMap();

  // ───────────── Faz geçişleri ─────────────

  /// role_reveal → night (gün 1) veya voting → night (gün+1)
  Future<void> startNight(Game g) => guard(() async {
        final day = g.phase == GamePhase.roleReveal ? g.dayNumber : g.dayNumber + 1;
        await _game(g.id).update({
          'phase': GamePhase.night.value,
          'dayNumber': day,
          'phaseEndsAt': _endsIn(g.settings.nightSeconds),
        });
      });

  Future<void> startDay(Game g) => guard(() => _game(g.id).update({
        'phase': GamePhase.day.value,
        'phaseEndsAt': _endsIn(g.settings.daySeconds),
      }));

  Future<void> startVoting(Game g) => guard(() => _game(g.id).update({
        'phase': GamePhase.voting.value,
        'phaseEndsAt': _endsIn(g.settings.voteSeconds),
      }));

  Future<void> setPaused(Game g, bool paused) => guard(() => _game(g.id).update({
        'status': (paused ? GameStatus.paused : GameStatus.active).value,
      }));

  /// FR-GAME-12 – oyun iptal: ödül dağıtılmaz, oda yeniden açılır.
  Future<void> abandon(Game g) => guard(() async {
        final b = fs.batch()
          ..update(_game(g.id), {'status': GameStatus.abandoned.value, 'phaseEndsAt': null})
          ..update(fs.rooms.doc(g.roomId), {
            'status': RoomStatus.open.value,
            'currentGameId': null,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        await b.commit();
      });

  // ───────────── Gece ─────────────

  /// Önizleme: yazmadan sonucu hesaplar. Eşitlikte [eng.NightResult.tieCandidates] dolu gelir.
  eng.NightResult previewNight(GameSnapshot s, List<NightAction> actions, {String? narratorChoice}) =>
      const eng.NightResolver().resolve(
        players: s.enginePlayers,
        actions: [
          for (final a in actions.where((a) => a.dayNumber == s.game.dayNumber))
            eng.NightAction(actorId: a.actorId, kind: toActionKind(a.actionType), targetId: a.targetId, text: a.text),
        ],
        rng: _rng,
        narratorChoice: narratorChoice,
      );

  /// FR-GAME-04, FR-GAME-05, FR-GAME-15 – gece sonucunu yazar.
  Future<eng.Winner?> commitNight(GameSnapshot s, eng.NightResult r, List<NightAction> actions) =>
      guard(() async {
        final g = s.game;
        final day = g.dayNumber;
        final b = fs.batch();
        final secrets = s.secretsById;

        // Ölüm
        if (r.victimId != null) {
          b.update(fs.gamePlayers(g.id).doc(r.victimId), {
            'isAlive': false,
            'diedOnDay': day,
            'deathCause': DeathCause.bitten.value,
            if (g.settings.revealRoleOnDeath) 'revealedRoleId': secrets[r.victimId]?.gameRoleId,
          });
        }
        // Kalıcı durumlar (doktor geçmişi, haberci hakkı)
        r.updatedPlayers.forEach((id, p) {
          final old = secrets[id];
          if (old == null) return;
          final update = <String, dynamic>{};
          if (p.doctorLastProtectedId != old.doctorLastProtectedId) {
            update['doctorLastProtectedId'] = p.doctorLastProtectedId;
          }
          if (p.doctorSelfProtectUsed != old.doctorSelfProtectUsed) {
            update['doctorSelfProtectUsed'] = p.doctorSelfProtectUsed;
          }
          if (p.actionUsesLeft != old.actionUsesLeft) update['actionUsesLeft'] = p.actionUsesLeft;
          if (update.isNotEmpty) b.update(fs.gameSecrets(g.id).doc(id), update);
        });
        // Özel sonuçlar (yalnızca sahibi görür)
        r.privateResults.forEach((id, pr) {
          b.update(fs.gameSecrets(g.id).doc(id), {
            'privateResults': FieldValue.arrayUnion([
              {'day': day, 'type': toActionType(pr.kind).value, 'targetId': pr.targetId, 'result': pr.result},
            ]),
          });
        });
        for (final lord in r.inspectedLordIds) {
          b.update(fs.gameSecrets(g.id).doc(lord), {'wasInspectedBySeer': true});
        }

        // Mizgin gazetesi (+ ödüller için özet veriler)
        final doctorIds = r.savedId == null
            ? const <String>[]
            : [
                for (final a in actions)
                  if (a.dayNumber == day && a.actionType == NightActionType.protect && a.targetId == r.savedId)
                    a.actorId,
              ];
        final seerHits = [
          for (final e in r.privateResults.entries)
            if (e.value.kind == eng.ActionKind.inspect &&
                e.value.result == 'vampire' &&
                secrets[e.key]?.gameRoleId == 'seer')
              e.key,
        ];
        b.set(
          fs.gameEvents(g.id).doc(),
          _event(day, GamePhase.morning, GameEventType.mizgin, _narrator.morningText(r, s.names, _rng), {
            'victimId': r.victimId,
            'savedId': r.savedId,
            'doctorIds': doctorIds,
            'seerHits': seerHits,
          }),
        );
        if (r.heraldNote case final note?) {
          final target = secrets[note.targetId];
          b.set(
            fs.gameEvents(g.id).doc(),
            _event(day, GamePhase.morning, GameEventType.heraldNote,
                _narrator.heraldText(note.text, s.names[note.targetId] ?? '?'), {
              'authorId': note.authorId,
              'targetId': note.targetId,
              'targetIsVampire': target?.team == Team.vampire,
            }),
          );
        }

        // Kazanma kontrolü
        final after = [for (final p in s.enginePlayers) r.updatedPlayers[p.id] ?? p];
        final winner = const eng.WinChecker().check(after);
        final aliveIds = [for (final p in after) if (p.alive) p.id];
        if (winner != null) {
          _finish(b, s, winner, aliveIds);
        } else {
          b.update(_game(g.id), {'phase': GamePhase.morning.value, 'aliveIds': aliveIds, 'phaseEndsAt': null});
        }
        await b.commit();
        return winner;
      });

  // ───────────── Oylama ─────────────

  eng.VoteResult previewVotes(GameSnapshot s, List<Vote> votes) => const eng.VoteResolver().resolve(
        players: s.enginePlayers,
        votes: {
          for (final v in votes.where((v) => v.dayNumber == s.game.dayNumber)) v.voterId: v.targetId,
        },
      );

  /// FR-GAME-07, FR-GAME-14 – oylama sonucunu yazar.
  Future<eng.Winner?> commitVotes(GameSnapshot s, eng.VoteResult r) => guard(() async {
        final g = s.game;
        final day = g.dayNumber;
        final b = fs.batch();
        r.rawCounts.forEach((target, votes) {
          b.update(fs.gamePlayers(g.id).doc(target), {'receivedVotesTotal': FieldValue.increment(votes)});
        });
        if (r.eliminatedId != null) {
          b.update(fs.gamePlayers(g.id).doc(r.eliminatedId), {
            'isAlive': false,
            'diedOnDay': day,
            'deathCause': DeathCause.voted.value,
            if (g.settings.revealRoleOnDeath) 'revealedRoleId': s.secretsById[r.eliminatedId]?.gameRoleId,
          });
        }
        b.set(
          fs.gameEvents(g.id).doc(),
          _event(day, GamePhase.voting, GameEventType.voteResult, _narrator.voteText(r, s.names, _rng), {
            'eliminatedId': r.eliminatedId,
            'tally': r.weightedTally,
          }),
        );
        final after = [
          for (final p in s.enginePlayers) p.id == r.eliminatedId ? p.copyWith(alive: false) : p,
        ];
        final winner = const eng.WinChecker().check(after, votedOutId: r.eliminatedId);
        final aliveIds = [for (final p in after) if (p.alive) p.id];
        if (winner != null) {
          _finish(b, s, winner, aliveIds, jesterId: winner == eng.Winner.jester ? r.eliminatedId : null);
        } else {
          b.update(_game(g.id), {'aliveIds': aliveIds, 'phaseEndsAt': null});
        }
        await b.commit();
        return winner;
      });

  // ───────────── Avcı ─────────────

  Future<eng.Winner?> applyHunterShot(GameSnapshot s, String hunterId, String targetId) => guard(() async {
        final shot = const eng.HunterRule().resolveShot(
          players: s.enginePlayers.map((p) => p.id == hunterId ? p.copyWith(alive: false) : p).toList(),
          hunterId: hunterId,
          targetId: targetId,
        );
        if (shot == null) throw const AppException('failed-precondition', 'Geçersiz Avcı hedefi.');
        final g = s.game;
        final b = fs.batch()
          ..update(fs.gamePlayers(g.id).doc(targetId), {
            'isAlive': false,
            'diedOnDay': g.dayNumber,
            'deathCause': DeathCause.hunter.value,
            if (g.settings.revealRoleOnDeath) 'revealedRoleId': s.secretsById[targetId]?.gameRoleId,
          })
          ..set(
            fs.gameEvents(g.id).doc(),
            _event(g.dayNumber, g.phase, GameEventType.hunterShot,
                '🔫 Son kurşun! ${s.names[hunterId]} düşerken ${s.names[targetId]}\'i de yanında götürdü.', {
              'hunterId': hunterId,
              'targetId': targetId,
              'targetIsVampire': s.secretsById[targetId]?.team == Team.vampire,
            }),
          );
        final after = [
          for (final p in s.enginePlayers) p.id == targetId ? p.copyWith(alive: false) : p,
        ];
        final winner = const eng.WinChecker().check(after);
        final aliveIds = [for (final p in after) if (p.alive) p.id];
        if (winner != null) {
          _finish(b, s, winner, aliveIds);
        } else {
          b.update(_game(g.id), {'aliveIds': aliveIds});
        }
        await b.commit();
        return winner;
      });

  // ───────────── Oyun sonu (ödüller: prompts/08) ─────────────

  void _finish(WriteBatch b, GameSnapshot s, eng.Winner w, List<String> aliveIds, {String? jesterId}) {
    final g = s.game;
    for (final p in s.players) {
      b.update(fs.gamePlayers(g.id).doc(p.uid), {'revealedRoleId': s.secretsById[p.uid]?.gameRoleId});
    }
    final text = w == eng.Winner.jester && jesterId != null
        ? _narrator.jesterWinText(s.names[jesterId] ?? '?')
        : _narrator.gameOverText(w);
    b.set(
      fs.gameEvents(g.id).doc(),
      _event(g.dayNumber, GamePhase.mvpVoting, GameEventType.gameOver, text, {'winner': toWinnerTeam(w).value}),
    );
    b.update(_game(g.id), {
      'phase': GamePhase.mvpVoting.value,
      'winnerTeam': toWinnerTeam(w).value,
      'aliveIds': aliveIds,
      'phaseEndsAt': _endsIn(60),
    });
  }

  // ───────────── Ödüller – docs/modules/card-rewards.md §4 ─────────────

  /// FR-REWARD-01 … 07. Sıra önemli: önce oyun `finished` yapılır (kurallar ödül yazımı için bunu şart koşar),
  /// sonra tek batch ile kartlar, istatistikler, başarımlar, bildirimler, ödül özeti ve odanın yeniden açılması.
  Future<void> distributeRewards(GameSnapshot s, List<MvpVote> mvpVotes) => guard(() async {
        final g = s.game;
        if (g.rewardsDistributed) return;
        final winner = g.winnerTeam ?? WinnerTeam.village;
        final mvpIds = const eng.VoteResolver().resolveMvp({for (final v in mvpVotes) v.voterId: v.targetId});

        // 1) Oyunu bitir
        await _game(g.id).update({
          'status': GameStatus.finished.value,
          'phase': GamePhase.finished.value,
          'mvpIds': mvpIds,
          'finishedAt': FieldValue.serverTimestamp(),
          'phaseEndsAt': null,
        });

        // 2) Katalog
        final cards = (await fs.cards.get()).docs.map(GameCard.fromDoc).toList();
        final sets = (await fs.cardSets.get()).docs.map(CardSet.fromDoc).toList();
        final achievements = (await fs.achievements.get()).docs.map(Achievement.fromDoc).toList();

        // 3) Hesapla (motor)
        final summaries = buildPlayerSummaries(
          players: s.players,
          secrets: s.secretsById,
          events: s.events,
          winner: winner,
        );
        final rewards = const eng.RewardCalculator().calculate(
          eng.GameSummary(winner: toEngWinner(winner), players: summaries, mvpIds: mvpIds),
          [
            for (final c in cards.where((c) => c.isActive))
              eng.CardRule(cardId: c.id, rule: toAwardRuleKey(c.awardRule), dropChance: c.dropChance),
          ],
          _rng,
        );

        // 4) Yaz
        final b = fs.batch();
        for (final p in s.players.where((p) => !p.uid.startsWith('bot_'))) {
          final r = rewards[p.uid]!;
          final owned = {for (final d in (await fs.userCards(p.uid).get()).docs) d.id};
          for (final cid in r.cardIds) {
            final ref = fs.userCards(p.uid).doc(cid);
            if (owned.contains(cid)) {
              b.update(ref, {
                'count': FieldValue.increment(1),
                'lastEarnedAt': FieldValue.serverTimestamp(),
                'lastGameId': g.id,
                'isNew': true,
              });
            } else {
              b.set(ref, UserCard(cardId: cid, lastGameId: g.id).toMap());
            }
          }

          final statsDoc = await fs.userStats.doc(p.uid).get();
          final old = statsDoc.exists
              ? UserStats.fromDoc(statsDoc)
              : UserStats(uid: p.uid, displayName: p.displayName, avatarId: p.avatarId);
          final roleKey = s.secretsById[p.uid]?.gameRoleId ?? 'villager';
          final isMvp = mvpIds.contains(p.uid);
          var after = old.copyWith(
            gamesPlayed: old.gamesPlayed + 1,
            wins: old.wins + (r.isWinner ? 1 : 0),
            losses: old.losses + (r.isWinner ? 0 : 1),
            winsByRole: r.isWinner ? {...old.winsByRole, roleKey: (old.winsByRole[roleKey] ?? 0) + 1} : null,
            mvpCount: old.mvpCount + (isMvp ? 1 : 0),
            seasonWins: old.seasonWins + (r.isWinner ? 1 : 0),
          );
          final alreadyEarned = {for (final d in (await fs.userAchievements(p.uid).get()).docs) d.id};
          final newAch = newlyEarnedAchievements(
            all: achievements,
            alreadyEarned: alreadyEarned,
            statsAfter: after,
            ownedCardIdsAfter: {...owned, ...r.cardIds},
            sets: sets,
            cards: cards,
          );
          final gained = r.xp + newAch.fold<int>(0, (total, a) => total + a.xpReward);
          final level = eng.LevelCalculator.levelFor(old.xp + gained);
          after = after.copyWith(
            xp: old.xp + gained,
            seasonXp: old.seasonXp + gained,
            level: level,
            title: eng.LevelCalculator.titleFor(level),
            lastGameId: g.id,
          );
          b.update(fs.userStats.doc(p.uid), {...after.toMap(), 'updatedAt': FieldValue.serverTimestamp()});
          for (final a in newAch) {
            b.set(fs.userAchievements(p.uid).doc(a.key), UserAchievement(achievementId: a.key, gameId: g.id).toMap());
          }
          b.set(
            fs.notifications(p.uid).doc(),
            AppNotification(
              id: '',
              type: NotificationType.newCard,
              title: '🃏 Gecenin ödülleri',
              body: '${r.cardIds.length} kart ve $gained XP kazandın'
                  '${newAch.isEmpty ? '' : ' · Yeni başarım: ${newAch.map((a) => a.name).join(', ')}'}',
              data: {'gameId': g.id, 'cardIds': r.cardIds},
            ).toMap(),
          );
        }

        b.set(
          fs.gameEvents(g.id).doc(),
          _event(g.dayNumber, GamePhase.finished, GameEventType.gameOver, 'Ödüller dağıtıldı 🃏', {
            'mvpIds': mvpIds,
            'rewards': {
              for (final e in rewards.entries)
                e.key: {'xp': e.value.xp, 'cardIds': e.value.cardIds, 'isWinner': e.value.isWinner},
            },
          }),
        );
        b.update(_game(g.id), {'rewardsDistributed': true});

        // Oda yeni oyun için açılır (FR-ROOM-09); gerçek oyuncuların "hazır" durumu sıfırlanır.
        for (final m in (await fs.roomMembers(g.roomId).get()).docs) {
          if (!m.id.startsWith('bot_')) b.update(m.reference, {'isReady': false});
        }
        b.update(fs.rooms.doc(g.roomId), {
          'status': RoomStatus.open.value,
          'currentGameId': null,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        await b.commit();
      });

  /// MVP oyu vermemiş botlar için rastgele oy.
  Future<int> botMvpVotes(GameSnapshot s, List<MvpVote> existing) => guard(() async {
        final done = {for (final v in existing) v.voterId};
        final b = fs.batch();
        var count = 0;
        for (final bot in s.players.where((p) => p.uid.startsWith('bot_') && !done.contains(p.uid))) {
          final pool = s.players.where((p) => p.uid != bot.uid).toList();
          b.set(
            fs.mvpVotes(s.game.id).doc(bot.uid),
            MvpVote(voterId: bot.uid, targetId: pool[_rng.nextInt(pool.length)].uid).toMap(),
          );
          count++;
        }
        if (count > 0) await b.commit();
        return count;
      });

  // ───────────── GELİŞTİRME: Test botları ─────────────

  /// Hamle yapmamış canlı botlar için rastgele gece aksiyonu gönderir (docs/06 §4.1).
  Future<int> botNightMoves(GameSnapshot s, List<NightAction> existing) => guard(() async {
        final g = s.game;
        final done = {for (final a in existing.where((a) => a.dayNumber == g.dayNumber)) a.actorId};
        final players = s.enginePlayers;
        final alive = players.where((p) => p.alive).toList();
        final dead = players.where((p) => !p.alive).toList();
        final b = fs.batch();
        var count = 0;
        for (final bot in alive.where((p) => p.id.startsWith('bot_') && !done.contains(p.id))) {
          final kind = bot.role.action;
          if (kind == null || kind == eng.ActionKind.heraldNote || kind == eng.ActionKind.hunterShot) continue;
          final pool = switch (kind) {
            eng.ActionKind.bite => alive.where((p) => !p.isVampire).toList(),
            eng.ActionKind.dig => dead,
            eng.ActionKind.protect => alive.where((p) => p.id != bot.doctorLastProtectedId).toList(),
            _ => alive.where((p) => p.id != bot.id).toList(),
          };
          if (pool.isEmpty) continue;
          final target = pool[_rng.nextInt(pool.length)];
          b.set(
            fs.nightActions(g.id).doc('${g.dayNumber}_${bot.id}'),
            NightAction(
              id: '',
              dayNumber: g.dayNumber,
              actorId: bot.id,
              actionType: toActionType(kind),
              targetId: target.id,
            ).toMap(),
          );
          count++;
        }
        if (count > 0) await b.commit();
        return count;
      });

  /// Oy vermemiş canlı botlar için rastgele oy gönderir.
  Future<int> botVotes(GameSnapshot s, List<Vote> existing) => guard(() async {
        final g = s.game;
        final done = {for (final v in existing.where((v) => v.dayNumber == g.dayNumber)) v.voterId};
        final alive = s.enginePlayers.where((p) => p.alive).toList();
        final b = fs.batch();
        var count = 0;
        for (final bot in alive.where((p) => p.id.startsWith('bot_') && !done.contains(p.id))) {
          final pool = alive.where((p) => p.id != bot.id).toList();
          if (pool.isEmpty) continue;
          b.set(
            fs.votes(g.id).doc('${g.dayNumber}_${bot.id}'),
            Vote(
              id: '',
              dayNumber: g.dayNumber,
              voterId: bot.id,
              targetId: pool[_rng.nextInt(pool.length)].id,
              weight: bot.role.voteWeight,
            ).toMap(),
          );
          count++;
        }
        if (count > 0) await b.commit();
        return count;
      });
}

final narratorRepositoryProvider = Provider<NarratorRepository>(
  (ref) => NarratorRepository(ref.watch(firestoreServiceProvider)),
);
