import 'dart:math';

import 'package:vampizgin/game_engine/game_engine.dart';

/// Seed verisindeki karakter rollerinin motor karşılıkları (docs/07 §3).
const roles = <String, RoleDef>{
  'vampire': RoleDef(key: 'vampire', side: Side.vampire, action: ActionKind.bite),
  'villager': RoleDef(key: 'villager', side: Side.village),
  'doctor': RoleDef(key: 'doctor', side: Side.village, action: ActionKind.protect),
  'seer': RoleDef(key: 'seer', side: Side.village, action: ActionKind.inspect),
  'hunter': RoleDef(key: 'hunter', side: Side.village, minPlayers: 8),
  'drunk': RoleDef(
      key: 'drunk', side: Side.village, action: ActionKind.inspect, displayAsRoleKey: 'seer', minPlayers: 8),
  'gravedigger': RoleDef(key: 'gravedigger', side: Side.village, action: ActionKind.dig, minPlayers: 12),
  'mukhtar': RoleDef(key: 'mukhtar', side: Side.village, voteWeight: 2, isPublic: true, minPlayers: 12),
  'herald': RoleDef(
      key: 'herald', side: Side.village, action: ActionKind.heraldNote, actionUses: 1, minPlayers: 8),
  'vampire_lord': RoleDef(
      key: 'vampire_lord', side: Side.vampire, appearsAs: Side.village, action: ActionKind.bite, minPlayers: 10),
  'jester': RoleDef(
      key: 'jester', side: Side.neutral, appearsAs: Side.village, winsWhenVotedOut: true, minPlayers: 8),
};

/// Kısa oyuncu kurucu: p('ali', 'vampire'), p('ayse', 'villager', alive: false)
EnginePlayer p(String id, String role, {bool alive = true, String? lastProtected, bool selfUsed = false, int? uses}) =>
    EnginePlayer(
      id: id,
      role: roles[role]!,
      alive: alive,
      doctorLastProtectedId: lastProtected,
      doctorSelfProtectUsed: selfUsed,
      actionUsesLeft: uses,
    );

NightAction act(String actor, ActionKind kind, String target, [String? text]) =>
    NightAction(actorId: actor, kind: kind, targetId: target, text: text);

/// Her çağrıda aynı değeri döndüren Random (şans kuralları için).
class FixedRandom implements Random {
  FixedRandom({this.value = 0.5, this.boolValue = false});

  final double value;
  final bool boolValue;

  @override
  double nextDouble() => value;

  @override
  bool nextBool() => boolValue;

  @override
  int nextInt(int max) => 0;
}
