import 'engine_models.dart';

/// Kazanma kontrolü – 07-game-rules §5, FR-GAME-09, FR-GAME-14
/// Her ölümden sonra çağrılır. Sıra önemlidir:
/// 1. Köy Delisi oylamayla elendiyse → Köy Delisi kazanır (her şeyden önce)
/// 2. Canlı vampir yoksa → Köy kazanır
/// 3. Canlı vampir ≥ canlı vampir olmayan → Vampirler kazanır (Köy Delisi vampir olmayan sayılır)
class WinChecker {
  const WinChecker();

  /// [players]: ölümler UYGULANMIŞ hâl. [votedOutId]: bu turda oylamayla elenen oyuncu.
  Winner? check(List<EnginePlayer> players, {String? votedOutId}) {
    if (votedOutId != null) {
      final out = players.where((p) => p.id == votedOutId).firstOrNull;
      if (out != null && out.role.winsWhenVotedOut) return Winner.jester;
    }
    final alive = players.where((p) => p.alive);
    final vampires = alive.where((p) => p.isVampire).length;
    final others = alive.length - vampires;
    if (vampires == 0) return Winner.village;
    if (vampires >= others) return Winner.vampire;
    return null;
  }
}
