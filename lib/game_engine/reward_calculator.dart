import 'dart:math';

import 'engine_models.dart';
import 'level_calculator.dart';

/// Ödül kartı kuralları – 07-game-rules §7 (docs/04 cards.awardRule değerleriyle aynı)
enum AwardRuleKey {
  participation,
  winAsVampire,
  winAsVillage,
  sneakiestVampire,
  doctorSave,
  seerFoundVampire,
  hunterTookVampire,
  mvp,
  survivorAllNights,
  jesterWin,
  heraldHit,
  lordFooledSeer,
  luckyDrop,
}

class CardRule {
  const CardRule({required this.cardId, required this.rule, this.dropChance});

  final String cardId;
  final AwardRuleKey rule;
  final double? dropChance;
}

/// Oyun boyunca bir oyuncu hakkında toplanan özet.
class PlayerSummary {
  const PlayerSummary({
    required this.id,
    required this.roleKey,
    required this.side,
    this.survived = false,
    this.receivedVotesTotal = 0,
    this.doctorSaves = 0,
    this.seerFoundVampire = false,
    this.hunterShotVampire = false,
    this.jesterVotedOut = false,
    this.heraldTargetWasVampire = false,
    this.lordInspectedBySeer = false,
  });

  final String id;
  final String roleKey;
  final Side side;
  final bool survived;
  final int receivedVotesTotal;
  final int doctorSaves;
  final bool seerFoundVampire;
  final bool hunterShotVampire;
  final bool jesterVotedOut;
  final bool heraldTargetWasVampire;
  final bool lordInspectedBySeer;
}

class GameSummary {
  const GameSummary({required this.winner, required this.players, this.mvpIds = const []});

  final Winner winner;
  final List<PlayerSummary> players;
  final List<String> mvpIds;
}

class PlayerReward {
  const PlayerReward({required this.playerId, required this.isWinner, required this.xp, required this.cardIds});

  final String playerId;
  final bool isWinner;
  final int xp;
  final List<String> cardIds;
}

/// Oyun sonu ödülleri – 07-game-rules §6–7, FR-REWARD-03, FR-REWARD-04
class RewardCalculator {
  const RewardCalculator();

  static const xpParticipation = 20;
  static const xpWin = 30;
  static const xpJesterWin = 50;
  static const xpSurvive = 10;
  static const xpMvp = 25;

  bool isWinner(PlayerSummary p, Winner w) => switch (w) {
        Winner.jester => p.jesterVotedOut,
        Winner.village => p.side == Side.village,
        Winner.vampire => p.side == Side.vampire,
      };

  Map<String, PlayerReward> calculate(GameSummary g, List<CardRule> activeCards, Random rng) {
    return {
      for (final p in g.players)
        p.id: () {
          final won = isWinner(p, g.winner);
          final isMvp = g.mvpIds.contains(p.id);

          var xp = xpParticipation;
          if (won) xp += g.winner == Winner.jester ? xpJesterWin : xpWin;
          if (p.survived) xp += xpSurvive;
          if (isMvp) xp += xpMvp;

          bool earns(CardRule c) => switch (c.rule) {
                AwardRuleKey.participation => true,
                AwardRuleKey.winAsVampire => won && p.side == Side.vampire,
                AwardRuleKey.winAsVillage => won && p.side == Side.village,
                AwardRuleKey.sneakiestVampire =>
                  won && p.side == Side.vampire && p.receivedVotesTotal == 0,
                AwardRuleKey.doctorSave => p.doctorSaves > 0,
                AwardRuleKey.seerFoundVampire => p.seerFoundVampire,
                AwardRuleKey.hunterTookVampire => p.hunterShotVampire,
                AwardRuleKey.mvp => isMvp,
                AwardRuleKey.survivorAllNights => won && p.survived,
                AwardRuleKey.jesterWin => g.winner == Winner.jester && p.jesterVotedOut,
                AwardRuleKey.heraldHit => p.heraldTargetWasVampire,
                AwardRuleKey.lordFooledSeer => p.lordInspectedBySeer && g.winner == Winner.vampire,
                AwardRuleKey.luckyDrop => rng.nextDouble() < (c.dropChance ?? 0),
              };

          return PlayerReward(
            playerId: p.id,
            isWinner: won,
            xp: xp,
            cardIds: [for (final c in activeCards) if (earns(c)) c.cardId],
          );
        }(),
    };
  }

  /// Yeni seviye ve unvan (FR-REWARD-03)
  ({int level, String title}) levelAfter(int totalXp) {
    final level = LevelCalculator.levelFor(totalXp);
    return (level: level, title: LevelCalculator.titleFor(level));
  }
}
