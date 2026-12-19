// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md
import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

/// 9 · games/{gameId}/secrets/{uid} (GİZLİ)
class GameSecret {
  const GameSecret({
    required this.uid,
    required this.gameRoleId,
    required this.displayRoleId,
    required this.team,
    this.allies = const [],
    this.privateResults = const [],
    this.doctorLastProtectedId,
    this.doctorSelfProtectUsed = false,
    this.actionUsesLeft,
    this.wasInspectedBySeer = false,
  });

  final String uid;
  final String gameRoleId;
  final String displayRoleId;
  final Team team;
  final List<String> allies;
  final List<Map<String, dynamic>> privateResults;
  final String? doctorLastProtectedId;
  final bool doctorSelfProtectUsed;
  final int? actionUsesLeft;
  final bool wasInspectedBySeer;

  factory GameSecret.fromMap(Map<String, dynamic> map, String id) => GameSecret(
        uid: map['uid'] as String? ?? id,
        gameRoleId: map['gameRoleId'] as String? ?? '',
        displayRoleId: map['displayRoleId'] as String? ?? '',
        team: Team.fromValue(map['team'] as String?),
        allies: List<String>.from(map['allies'] as List? ?? const []),
        privateResults: (map['privateResults'] as List? ?? const []).map((e) => Map<String, dynamic>.from(e as Map)).toList(),
        doctorLastProtectedId: map['doctorLastProtectedId'] as String?,
        doctorSelfProtectUsed: map['doctorSelfProtectUsed'] as bool? ?? false,
        actionUsesLeft: (map['actionUsesLeft'] as num?)?.toInt(),
        wasInspectedBySeer: map['wasInspectedBySeer'] as bool? ?? false,
      );

  factory GameSecret.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      GameSecret.fromMap(doc.data() ?? const {}, doc.id);

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'gameRoleId': gameRoleId,
        'displayRoleId': displayRoleId,
        'team': team.value,
        'allies': allies,
        'privateResults': privateResults,
        'doctorLastProtectedId': doctorLastProtectedId,
        'doctorSelfProtectUsed': doctorSelfProtectUsed,
        'actionUsesLeft': actionUsesLeft,
        'wasInspectedBySeer': wasInspectedBySeer,
      };

  GameSecret copyWith({
    String? uid,
    String? gameRoleId,
    String? displayRoleId,
    Team? team,
    List<String>? allies,
    List<Map<String, dynamic>>? privateResults,
    String? doctorLastProtectedId,
    bool? doctorSelfProtectUsed,
    int? actionUsesLeft,
    bool? wasInspectedBySeer,
  }) =>
      GameSecret(
        uid: uid ?? this.uid,
        gameRoleId: gameRoleId ?? this.gameRoleId,
        displayRoleId: displayRoleId ?? this.displayRoleId,
        team: team ?? this.team,
        allies: allies ?? this.allies,
        privateResults: privateResults ?? this.privateResults,
        doctorLastProtectedId: doctorLastProtectedId ?? this.doctorLastProtectedId,
        doctorSelfProtectUsed: doctorSelfProtectUsed ?? this.doctorSelfProtectUsed,
        actionUsesLeft: actionUsesLeft ?? this.actionUsesLeft,
        wasInspectedBySeer: wasInspectedBySeer ?? this.wasInspectedBySeer,
      );
}
