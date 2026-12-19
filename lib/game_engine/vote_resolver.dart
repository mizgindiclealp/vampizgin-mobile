import 'dart:math';

import 'engine_models.dart';

/// Gündüz oylaması – 07-game-rules §4.6, FR-GAME-07
/// - Yalnızca canlı oyuncuların oyu sayılır; ölü hedefe verilen oy geçersizdir.
/// - Muhtarın oyu [RoleDef.voteWeight] kadar (2) sayılır.
/// - En çok oyu alan elenir; EŞİTLİKTE KİMSE ELENMEZ. Herkes pas derse kimse elenmez.
class VoteResolver {
  const VoteResolver();

  /// [votes]: oy veren → hedef (null = pas)
  VoteResult resolve({required List<EnginePlayer> players, required Map<String, String?> votes}) {
    final byId = {for (final p in players) p.id: p};
    final weighted = <String, int>{};
    final raw = <String, int>{};

    votes.forEach((voterId, targetId) {
      final voter = byId[voterId];
      if (voter == null || !voter.alive || targetId == null) return;
      final target = byId[targetId];
      if (target == null || !target.alive) return;
      weighted[targetId] = (weighted[targetId] ?? 0) + voter.role.voteWeight;
      raw[targetId] = (raw[targetId] ?? 0) + 1;
    });

    if (weighted.isEmpty) return VoteResult(weightedTally: weighted, rawCounts: raw);
    final top = weighted.values.reduce(max);
    final leaders = [for (final e in weighted.entries) if (e.value == top) e.key];
    return VoteResult(
      weightedTally: weighted,
      rawCounts: raw,
      eliminatedId: leaders.length == 1 ? leaders.single : null,
      isTie: leaders.length > 1,
    );
  }

  /// MVP oylaması – 07 §6.2. Kendine oy geçersiz. Eşitlikte hepsi MVP.
  List<String> resolveMvp(Map<String, String> votes) {
    final counts = <String, int>{};
    votes.forEach((voter, target) {
      if (voter == target) return;
      counts[target] = (counts[target] ?? 0) + 1;
    });
    if (counts.isEmpty) return const [];
    final top = counts.values.reduce(max);
    return [for (final e in counts.entries) if (e.value == top) e.key]..sort();
  }
}

/// Avcı atışı – 07-game-rules §3 (Avcı). Öldüğünde bir oyuncuyu yanında götürür.
class HunterRule {
  const HunterRule();

  /// Geçerliyse ölen oyuncunun kimliği, değilse null.
  String? resolveShot({
    required List<EnginePlayer> players,
    required String hunterId,
    required String targetId,
  }) {
    final byId = {for (final p in players) p.id: p};
    final hunter = byId[hunterId];
    final target = byId[targetId];
    if (hunter == null || target == null) return null;
    if (hunter.role.key != 'hunter' || !target.alive || targetId == hunterId) return null;
    return targetId;
  }
}
