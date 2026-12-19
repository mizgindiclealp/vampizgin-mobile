// Vampizgin oyun motoru – SAF DART
// Bu klasörde package:flutter veya Firebase importu YASAKTIR (docs/03 §4 madde 2).
// Firestore modelleri (lib/models) ile dönüşüm repository katmanında yapılır.

/// Takım. 07-game-rules §1
enum Side { village, vampire, neutral }

/// Gece aksiyonları. 07-game-rules §3
enum ActionKind { bite, protect, inspect, dig, heraldNote, hunterShot }

/// Oyunun kazananı. 07-game-rules §5
enum Winner { village, vampire, jester }

/// Karakter rolü tanımı (motorun ihtiyaç duyduğu kadarı).
class RoleDef {
  const RoleDef({
    required this.key,
    required this.side,
    Side? appearsAs,
    this.action,
    this.actionUses,
    this.displayAsRoleKey,
    this.voteWeight = 1,
    this.isPublic = false,
    this.winsWhenVotedOut = false,
    this.minPlayers = 5,
  }) : appearsAs = appearsAs ?? side;

  final String key;
  final Side side;

  /// Gözcü sorgusunda görünen takım (Vampir Lordu, Köy Delisi → village).
  final Side appearsAs;
  final ActionKind? action;

  /// Oyun boyunca kullanım hakkı (null = sınırsız). Haberci: 1
  final int? actionUses;

  /// Oyuncuya gösterilen rol (Sarhoş Köylü → 'seer').
  final String? displayAsRoleKey;
  final int voteWeight;
  final bool isPublic;

  /// Köy Delisi: oylamayla elenirse tek başına kazanır.
  final bool winsWhenVotedOut;
  final int minPlayers;

  /// Kendini başka rol sanan ve sonuçları güvenilmez olan rol (Sarhoş Köylü).
  bool get isUnreliable => displayAsRoleKey != null && displayAsRoleKey != key;
}

/// Rol dağıtımı sonucu: bir oyuncunun gizli kimliği.
class Assignment {
  const Assignment({
    required this.playerId,
    required this.roleKey,
    required this.displayRoleKey,
    required this.side,
    this.allies = const [],
    this.actionUsesLeft,
  });

  final String playerId;
  final String roleKey;
  final String displayRoleKey;
  final Side side;

  /// Vampirler için diğer vampir oyuncuların kimlikleri.
  final List<String> allies;
  final int? actionUsesLeft;
}

/// Motorun gördüğü oyuncu durumu (bir gece / oylama anında).
class EnginePlayer {
  const EnginePlayer({
    required this.id,
    required this.role,
    this.alive = true,
    this.doctorLastProtectedId,
    this.doctorSelfProtectUsed = false,
    this.actionUsesLeft,
  });

  final String id;
  final RoleDef role;
  final bool alive;
  final String? doctorLastProtectedId;
  final bool doctorSelfProtectUsed;
  final int? actionUsesLeft;

  Side get side => role.side;
  bool get isVampire => role.side == Side.vampire;

  EnginePlayer copyWith({
    bool? alive,
    String? doctorLastProtectedId,
    bool? doctorSelfProtectUsed,
    int? actionUsesLeft,
  }) =>
      EnginePlayer(
        id: id,
        role: role,
        alive: alive ?? this.alive,
        doctorLastProtectedId: doctorLastProtectedId ?? this.doctorLastProtectedId,
        doctorSelfProtectUsed: doctorSelfProtectUsed ?? this.doctorSelfProtectUsed,
        actionUsesLeft: actionUsesLeft ?? this.actionUsesLeft,
      );
}

/// Bir oyuncunun gece gönderdiği aksiyon.
class NightAction {
  const NightAction({required this.actorId, required this.kind, required this.targetId, this.text});

  final String actorId;
  final ActionKind kind;
  final String targetId;

  /// Yalnızca Haberci notu için.
  final String? text;
}

/// Gözcü / Sarhoş Köylü / Mezar Kazıcı'ya özel sonuç.
class PrivateResult {
  const PrivateResult({required this.kind, required this.targetId, required this.result});

  final ActionKind kind;
  final String targetId;

  /// inspect → Side.name ('village' | 'vampire'), dig → rol anahtarı
  final String result;
}

class HeraldNote {
  const HeraldNote({required this.authorId, required this.targetId, required this.text});

  final String authorId;
  final String targetId;
  final String text;
}

/// Gece çözümlemesinin sonucu. 07-game-rules §4.3
class NightResult {
  const NightResult({
    this.victimId,
    this.savedId,
    this.tieCandidates = const [],
    this.privateResults = const {},
    this.heraldNote,
    this.inspectedLordIds = const {},
    this.updatedPlayers = const {},
  });

  /// Ölen oyuncu (yoksa null).
  final String? victimId;

  /// Isırılan ama Doktor tarafından kurtarılan oyuncu.
  final String? savedId;

  /// Vampir oyları eşitse aday listesi; anlatıcı birini seçip tekrar çözümlemeli.
  final List<String> tieCandidates;
  final Map<String, PrivateResult> privateResults;
  final HeraldNote? heraldNote;

  /// Bu gece gerçek Gözcü tarafından sorgulanan Vampir Lordları.
  final Set<String> inspectedLordIds;

  /// Kalıcı durumu değişen oyuncular (doktor koruma geçmişi, haberci hakkı, ölüm).
  final Map<String, EnginePlayer> updatedPlayers;

  bool get needsNarratorDecision => tieCandidates.isNotEmpty;

  /// Ölen oyuncu Avcı ise sabah hedef seçmesi gerekir.
  String? hunterPendingId(Map<String, EnginePlayer> players) =>
      victimId != null && players[victimId]?.role.key == 'hunter' ? victimId : null;
}

class VoteResult {
  const VoteResult({
    required this.weightedTally,
    required this.rawCounts,
    this.eliminatedId,
    this.isTie = false,
  });

  /// Hedef → ağırlıklı oy (Muhtar 2 sayılır).
  final Map<String, int> weightedTally;

  /// Hedef → ham oy sayısı (Gecenin En Sinsi Vampiri kartı için).
  final Map<String, int> rawCounts;
  final String? eliminatedId;
  final bool isTie;
}
