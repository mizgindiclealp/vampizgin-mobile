// Oyun sonu özetleri – Firestore'a dokunmayan, test edilebilir yardımcılar.
// docs/modules/card-rewards.md §4, docs/modules/game-engine.md §4.1 (olay verileri)
import '../game_engine/game_engine.dart' as eng;
import '../models/models.dart';
import '../repositories/engine_mappers.dart';

/// Oyun boyunca yazılan olaylardan her oyuncunun ödül özetini çıkarır.
List<eng.PlayerSummary> buildPlayerSummaries({
  required List<GamePlayer> players,
  required Map<String, GameSecret> secrets,
  required List<GameEvent> events,
  required WinnerTeam winner,
}) {
  final mizgin = events.where((e) => e.type == GameEventType.mizgin);
  final shots = events.where((e) => e.type == GameEventType.hunterShot);
  final notes = events.where((e) => e.type == GameEventType.heraldNote);

  List<String> list(Object? v) => [for (final x in (v as List?) ?? const []) x as String];

  return [
    for (final p in players)
      () {
        final s = secrets[p.uid];
        final roleKey = s?.gameRoleId ?? 'villager';
        return eng.PlayerSummary(
          id: p.uid,
          roleKey: roleKey,
          side: toSide(s?.team ?? Team.village),
          survived: p.isAlive,
          receivedVotesTotal: p.receivedVotesTotal,
          doctorSaves: mizgin.where((e) => list(e.data['doctorIds']).contains(p.uid)).length,
          seerFoundVampire: mizgin.any((e) => list(e.data['seerHits']).contains(p.uid)),
          hunterShotVampire:
              shots.any((e) => e.data['hunterId'] == p.uid && e.data['targetIsVampire'] == true),
          jesterVotedOut: winner == WinnerTeam.jester &&
              s?.team == Team.neutral &&
              p.deathCause == DeathCause.voted,
          heraldTargetWasVampire:
              notes.any((e) => e.data['authorId'] == p.uid && e.data['targetIsVampire'] == true),
          lordInspectedBySeer: s?.wasInspectedBySeer ?? false,
        );
      }(),
  ];
}

/// Yeni kazanılan başarımlar (daha önce kazanılmamış olanlar). FR-REWARD-07
List<Achievement> newlyEarnedAchievements({
  required List<Achievement> all,
  required Set<String> alreadyEarned,
  required UserStats statsAfter,
  required Set<String> ownedCardIdsAfter,
  required List<CardSet> sets,
  required List<GameCard> cards,
}) {
  bool met(Achievement a) => switch (a.conditionType) {
        AchievementCondition.gamesPlayed => statsAfter.gamesPlayed >= a.conditionValue,
        AchievementCondition.wins => statsAfter.wins >= a.conditionValue,
        AchievementCondition.winsAsRole =>
          (statsAfter.winsByRole[a.conditionRoleId] ?? 0) >= a.conditionValue,
        AchievementCondition.mvpCount => statsAfter.mvpCount >= a.conditionValue,
        AchievementCondition.setComplete => sets.any((set) {
            if (set.rewardAchievementId != a.key) return false;
            final setCards = cards.where((c) => c.setId == set.id && c.isActive).map((c) => c.id);
            return setCards.isNotEmpty && setCards.every(ownedCardIdsAfter.contains);
          }),
      };
  return [
    for (final a in all)
      if (a.isActive && !alreadyEarned.contains(a.key) && met(a)) a,
  ];
}
