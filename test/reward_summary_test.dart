// Oyun sonu özeti ve başarım kontrolü – docs/modules/card-rewards.md §4
import 'package:flutter_test/flutter_test.dart';
import 'package:vampizgin/game_engine/game_engine.dart' as eng;
import 'package:vampizgin/models/models.dart';
import 'package:vampizgin/services/reward_summary.dart';

GameEvent ev(GameEventType t, Map<String, dynamic> data, [int day = 1]) =>
    GameEvent(id: 'e', dayNumber: day, phase: GamePhase.morning, type: t, text: '', data: data);

GameSecret sec(String uid, String role, Team team, {bool inspected = false}) =>
    GameSecret(uid: uid, gameRoleId: role, displayRoleId: role, team: team, wasInspectedBySeer: inspected);

GamePlayer pl(String uid, {bool alive = true, int votes = 0, DeathCause? cause}) =>
    GamePlayer(uid: uid, displayName: uid, avatarId: 'avatar_1', isAlive: alive, receivedVotesTotal: votes, deathCause: cause);

void main() {
  test('Olaylardan oyuncu özetleri çıkarılır', () {
    final s = buildPlayerSummaries(
      winner: WinnerTeam.village,
      players: [pl('d'), pl('s'), pl('h', alive: false), pl('n'), pl('l', alive: false, votes: 3)],
      secrets: {
        'd': sec('d', 'doctor', Team.village),
        's': sec('s', 'seer', Team.village),
        'h': sec('h', 'hunter', Team.village),
        'n': sec('n', 'herald', Team.village),
        'l': sec('l', 'vampire_lord', Team.vampire, inspected: true),
      },
      events: [
        ev(GameEventType.mizgin, {'doctorIds': ['d'], 'seerHits': ['s']}),
        ev(GameEventType.mizgin, {'doctorIds': ['d'], 'seerHits': []}, 2),
        ev(GameEventType.hunterShot, {'hunterId': 'h', 'targetIsVampire': true}),
        ev(GameEventType.heraldNote, {'authorId': 'n', 'targetIsVampire': true}),
      ],
    );
    final by = {for (final x in s) x.id: x};
    expect(by['d']!.doctorSaves, 2);
    expect(by['s']!.seerFoundVampire, isTrue);
    expect(by['h']!.hunterShotVampire, isTrue);
    expect(by['h']!.survived, isFalse);
    expect(by['n']!.heraldTargetWasVampire, isTrue);
    expect(by['l']!.lordInspectedBySeer, isTrue);
    expect(by['l']!.receivedVotesTotal, 3);
    expect(by['l']!.side, eng.Side.vampire);
  });

  test('Köy Delisi yalnızca oylamayla elenip kazanırsa işaretlenir', () {
    List<eng.PlayerSummary> run(WinnerTeam w, DeathCause c) => buildPlayerSummaries(
          winner: w,
          players: [pl('j', alive: false, cause: c)],
          secrets: {'j': sec('j', 'jester', Team.neutral)},
          events: const [],
        );
    expect(run(WinnerTeam.jester, DeathCause.voted).single.jesterVotedOut, isTrue);
    expect(run(WinnerTeam.village, DeathCause.voted).single.jesterVotedOut, isFalse);
    expect(run(WinnerTeam.jester, DeathCause.bitten).single.jesterVotedOut, isFalse);
  });

  group('Başarımlar (FR-REWARD-07)', () {
    const achievements = [
      Achievement(key: 'first_game', name: 'İlk Gece', description: '', conditionType: AchievementCondition.gamesPlayed, conditionValue: 1, iconAsset: ''),
      Achievement(key: 'first_win', name: 'İlk Zafer', description: '', conditionType: AchievementCondition.wins, conditionValue: 1, iconAsset: ''),
      Achievement(key: 'vampire_master', name: 'Vampir Ustası', description: '', conditionType: AchievementCondition.winsAsRole, conditionValue: 5, conditionRoleId: 'vampire', iconAsset: ''),
      Achievement(key: 'set_x', name: 'Set', description: '', conditionType: AchievementCondition.setComplete, conditionValue: 2, iconAsset: ''),
    ];
    const sets = [CardSet(id: 's1', name: 'S', description: '', coverAsset: '', rewardAchievementId: 'set_x')];
    const cards = [
      GameCard(id: 'a', name: 'A', lore: '', setId: 's1', rarity: Rarity.common, awardRule: AwardRule.participation, imageAsset: ''),
      GameCard(id: 'b', name: 'B', lore: '', setId: 's1', rarity: Rarity.rare, awardRule: AwardRule.mvp, imageAsset: ''),
    ];

    test('İlk oyun + ilk zafer, daha önce kazanılan tekrar verilmez', () {
      final r = newlyEarnedAchievements(
        all: achievements,
        alreadyEarned: {'first_game'},
        statsAfter: const UserStats(uid: 'u', displayName: 'u', avatarId: 'a', gamesPlayed: 1, wins: 1),
        ownedCardIdsAfter: {'a'},
        sets: sets,
        cards: cards,
      );
      expect(r.map((a) => a.key), ['first_win']);
    });

    test('T-CR-06 setin son kartı → set başarımı', () {
      final r = newlyEarnedAchievements(
        all: achievements,
        alreadyEarned: const {},
        statsAfter: const UserStats(uid: 'u', displayName: 'u', avatarId: 'a', winsByRole: {'vampire': 5}),
        ownedCardIdsAfter: {'a', 'b'},
        sets: sets,
        cards: cards,
      );
      expect(r.map((a) => a.key).toSet(), {'vampire_master', 'set_x'});
    });
  });
}
