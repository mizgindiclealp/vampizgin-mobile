// Firestore modelleri ↔ oyun motoru dönüşümleri.
// Motor saf Dart'tır ve lib/models'u tanımaz (docs/03 §4.2); köprü burasıdır.
import '../game_engine/game_engine.dart' as eng;
import '../models/models.dart';

eng.Side toSide(Team t) => switch (t) {
      Team.village => eng.Side.village,
      Team.vampire => eng.Side.vampire,
      Team.neutral => eng.Side.neutral,
    };

Team toTeam(eng.Side s) => switch (s) {
      eng.Side.village => Team.village,
      eng.Side.vampire => Team.vampire,
      eng.Side.neutral => Team.neutral,
    };

eng.ActionKind toActionKind(NightActionType t) => switch (t) {
      NightActionType.bite => eng.ActionKind.bite,
      NightActionType.protect => eng.ActionKind.protect,
      NightActionType.inspect => eng.ActionKind.inspect,
      NightActionType.dig => eng.ActionKind.dig,
      NightActionType.heraldNote => eng.ActionKind.heraldNote,
      NightActionType.hunterShot => eng.ActionKind.hunterShot,
    };

NightActionType toActionType(eng.ActionKind k) => switch (k) {
      eng.ActionKind.bite => NightActionType.bite,
      eng.ActionKind.protect => NightActionType.protect,
      eng.ActionKind.inspect => NightActionType.inspect,
      eng.ActionKind.dig => NightActionType.dig,
      eng.ActionKind.heraldNote => NightActionType.heraldNote,
      eng.ActionKind.hunterShot => NightActionType.hunterShot,
    };

WinnerTeam toWinnerTeam(eng.Winner w) => switch (w) {
      eng.Winner.village => WinnerTeam.village,
      eng.Winner.vampire => WinnerTeam.vampire,
      eng.Winner.jester => WinnerTeam.jester,
    };

eng.Winner toEngWinner(WinnerTeam w) => switch (w) {
      WinnerTeam.village => eng.Winner.village,
      WinnerTeam.vampire => eng.Winner.vampire,
      WinnerTeam.jester => eng.Winner.jester,
    };

/// Model ve motor enum adları birebir aynıdır (participation, winAsVampire, …).
eng.AwardRuleKey toAwardRuleKey(AwardRule r) => eng.AwardRuleKey.values.byName(r.name);

eng.RoleDef toRoleDef(GameRole r) => eng.RoleDef(
      key: r.key,
      side: toSide(r.team),
      appearsAs: toSide(r.appearsAsTeam),
      action: r.nightAction == null ? null : toActionKind(r.nightAction!),
      actionUses: r.actionUses,
      displayAsRoleKey: r.displayAsRoleId,
      voteWeight: r.voteWeight,
      isPublic: r.isPublic,
      winsWhenVotedOut: r.winCondition == WinCondition.votedOut,
      minPlayers: r.minPlayers,
    );

Map<String, eng.RoleDef> toRoleDefs(Iterable<GameRole> roles) =>
    {for (final r in roles) r.key: toRoleDef(r)};
