// Ödül kartı ve seviye testleri – docs/modules/card-rewards.md §8 (T-CR-*)
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vampizgin/game_engine/game_engine.dart';

import 'fixtures.dart';

/// Seed'deki 13 kartın kuralları (docs/07 §7)
const cards = [
  CardRule(cardId: 'village_square', rule: AwardRuleKey.participation),
  CardRule(cardId: 'lord_of_night', rule: AwardRuleKey.winAsVampire),
  CardRule(cardId: 'dawn_keepers', rule: AwardRuleKey.winAsVillage),
  CardRule(cardId: 'sneakiest_vampire', rule: AwardRuleKey.sneakiestVampire),
  CardRule(cardId: 'saviour_doctor', rule: AwardRuleKey.doctorSave),
  CardRule(cardId: 'sharp_eyed', rule: AwardRuleKey.seerFoundVampire),
  CardRule(cardId: 'last_bullet', rule: AwardRuleKey.hunterTookVampire),
  CardRule(cardId: 'star_of_night', rule: AwardRuleKey.mvp),
  CardRule(cardId: 'immortal_villager', rule: AwardRuleKey.survivorAllNights),
  CardRule(cardId: 'last_laughing_fool', rule: AwardRuleKey.jesterWin),
  CardRule(cardId: 'headline', rule: AwardRuleKey.heraldHit),
  CardRule(cardId: 'masked_lord', rule: AwardRuleKey.lordFooledSeer),
  CardRule(cardId: 'blood_moon', rule: AwardRuleKey.luckyDrop, dropChance: 0.03),
];

void main() {
  const calc = RewardCalculator();
  final noLuck = FixedRandom(value: 0.99); // Kanlı Ay düşmez

  PlayerSummary s(String id, String role, Side side,
          {bool survived = false,
          int votes = 0,
          int saves = 0,
          bool seerHit = false,
          bool hunterHit = false,
          bool jesterOut = false,
          bool heraldHit = false,
          bool lordFooled = false}) =>
      PlayerSummary(
        id: id,
        roleKey: role,
        side: side,
        survived: survived,
        receivedVotesTotal: votes,
        doctorSaves: saves,
        seerFoundVampire: seerHit,
        hunterShotVampire: hunterHit,
        jesterVotedOut: jesterOut,
        heraldTargetWasVampire: heraldHit,
        lordInspectedBySeer: lordFooled,
      );

  test('T-CR-01 vampir hiç oy almadan kazandı', () {
    final r = calc.calculate(
      GameSummary(winner: Winner.vampire, players: [s('v', 'vampire', Side.vampire)]),
      cards,
      noLuck,
    );
    expect(r['v']!.cardIds.toSet(), {'village_square', 'lord_of_night', 'sneakiest_vampire'});
    expect(r['v']!.isWinner, isTrue);
  });

  test('Oy alan vampir "en sinsi" kartını alamaz', () {
    final r = calc.calculate(
      GameSummary(winner: Winner.vampire, players: [s('v', 'vampire', Side.vampire, votes: 2)]),
      cards,
      noLuck,
    );
    expect(r['v']!.cardIds, isNot(contains('sneakiest_vampire')));
  });

  test('T-CR-02 doktor 1 kurtarma, köy kaybetti', () {
    final r = calc.calculate(
      GameSummary(winner: Winner.vampire, players: [s('d', 'doctor', Side.village, saves: 1)]),
      cards,
      noLuck,
    );
    expect(r['d']!.cardIds.toSet(), {'village_square', 'saviour_doctor'});
    expect(r['d']!.isWinner, isFalse);
  });

  test('T-CR-03 MVP eşitliği → iki oyuncu da MVP kartı alır', () {
    const v = VoteResolver();
    final mvps = v.resolveMvp({'a': 'b', 'b': 'a', 'c': 'a', 'd': 'b'});
    expect(mvps, ['a', 'b']);
    final r = calc.calculate(
      GameSummary(
        winner: Winner.village,
        mvpIds: mvps,
        players: [s('a', 'villager', Side.village), s('b', 'villager', Side.village), s('c', 'vampire', Side.vampire)],
      ),
      cards,
      noLuck,
    );
    expect(r['a']!.cardIds, contains('star_of_night'));
    expect(r['b']!.cardIds, contains('star_of_night'));
    expect(r['c']!.cardIds, isNot(contains('star_of_night')));
  });

  test('T-CR-04 şans < 0.03 → Kanlı Ay', () {
    final lucky = calc.calculate(
      GameSummary(winner: Winner.village, players: [s('a', 'villager', Side.village)]),
      cards,
      FixedRandom(value: 0.01),
    );
    expect(lucky['a']!.cardIds, contains('blood_moon'));
    final unlucky = calc.calculate(
      GameSummary(winner: Winner.village, players: [s('a', 'villager', Side.village)]),
      cards,
      FixedRandom(value: 0.05),
    );
    expect(unlucky['a']!.cardIds, isNot(contains('blood_moon')));
  });

  test('Kanlı Ay uzun vadede ~%3', () {
    final rng = Random(7);
    var hits = 0;
    for (var i = 0; i < 5000; i++) {
      final r = calc.calculate(
          GameSummary(winner: Winner.village, players: [s('a', 'villager', Side.village)]), cards, rng);
      if (r['a']!.cardIds.contains('blood_moon')) hits++;
    }
    expect(hits, inInclusiveRange(100, 200)); // 5000 × 0.03 = 150
  });

  test('Hayatta kalan kazanan → Ölümsüz Köylü; XP hesabı', () {
    final r = calc.calculate(
      GameSummary(
        winner: Winner.village,
        mvpIds: const ['a'],
        players: [s('a', 'villager', Side.village, survived: true), s('b', 'seer', Side.village, seerHit: true)],
      ),
      cards,
      noLuck,
    );
    expect(r['a']!.cardIds, containsAll(['immortal_villager', 'dawn_keepers', 'star_of_night']));
    expect(r['a']!.xp, 20 + 30 + 10 + 25);
    expect(r['b']!.cardIds, containsAll(['sharp_eyed', 'dawn_keepers']));
    expect(r['b']!.cardIds, isNot(contains('immortal_villager')));
    expect(r['b']!.xp, 20 + 30);
  });

  test('T-CR-07 XP 450 → seviye 4, "Meraklı Komşu"', () {
    final l = calc.levelAfter(450);
    expect(l.level, 4);
    expect(l.title, 'Meraklı Komşu');
    expect(LevelCalculator.levelFor(0), 1);
    expect(LevelCalculator.titleFor(1), 'Acemi Köylü');
    expect(LevelCalculator.titleFor(15), 'Vampizgin Efsanesi');
  });

  test('T-CR-09 Köy Delisi oylamayla elendi → yalnız o kazanır, +50 XP', () {
    final r = calc.calculate(
      GameSummary(winner: Winner.jester, players: [
        s('j', 'jester', Side.neutral, jesterOut: true),
        s('a', 'villager', Side.village, survived: true),
        s('v', 'vampire', Side.vampire, survived: true),
      ]),
      cards,
      noLuck,
    );
    expect(r['j']!.cardIds.toSet(), {'village_square', 'last_laughing_fool'});
    expect(r['j']!.xp, 20 + 50);
    expect(r['a']!.isWinner, isFalse);
    expect(r['v']!.isWinner, isFalse);
    expect(r['a']!.cardIds, isNot(contains('dawn_keepers')));
    expect(r['v']!.cardIds, isNot(contains('lord_of_night')));
  });

  test('Köy kazanırsa hayattaki Köy Delisi kaybeder', () {
    final r = calc.calculate(
      GameSummary(winner: Winner.village, players: [s('j', 'jester', Side.neutral, survived: true)]),
      cards,
      noLuck,
    );
    expect(r['j']!.isWinner, isFalse);
    expect(r['j']!.cardIds, ['village_square']);
  });

  test('T-CR-10 Habercinin hedefi vampir → Manşet', () {
    final r = calc.calculate(
      GameSummary(winner: Winner.vampire, players: [s('h', 'herald', Side.village, heraldHit: true)]),
      cards,
      noLuck,
    );
    expect(r['h']!.cardIds, contains('headline'));
  });

  test('T-CR-11 Vampir Lordu sorgulandı, vampirler kazandı → Maskeli Lord', () {
    final r = calc.calculate(
      GameSummary(winner: Winner.vampire, players: [s('l', 'vampire_lord', Side.vampire, votes: 1, lordFooled: true)]),
      cards,
      noLuck,
    );
    expect(r['l']!.cardIds.toSet(), {'village_square', 'lord_of_night', 'masked_lord'});
  });

  test('Lord sorgulandı ama köy kazandı → Maskeli Lord yok', () {
    final r = calc.calculate(
      GameSummary(winner: Winner.village, players: [s('l', 'vampire_lord', Side.vampire, lordFooled: true)]),
      cards,
      noLuck,
    );
    expect(r['l']!.cardIds, isNot(contains('masked_lord')));
  });
}
