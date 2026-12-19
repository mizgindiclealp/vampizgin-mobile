// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md
import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

/// 4 · game_roles/{gameRoleId}
class GameRole {
  const GameRole({
    required this.key,
    required this.name,
    required this.team,
    required this.appearsAsTeam,
    required this.winCondition,
    this.nightAction,
    this.actionUses,
    this.displayAsRoleId,
    this.voteWeight = 1,
    this.isPublic = false,
    required this.description,
    required this.imageAsset,
    this.minPlayers = 5,
    this.isActive = true,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
  });

  final String key;
  final String name;
  final Team team;
  final Team appearsAsTeam;
  final WinCondition winCondition;
  final NightActionType? nightAction;
  final int? actionUses;
  final String? displayAsRoleId;
  final int voteWeight;
  final bool isPublic;
  final String description;
  final String imageAsset;
  final int minPlayers;
  final bool isActive;
  final String? createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory GameRole.fromMap(Map<String, dynamic> map, String id) => GameRole(
        key: map['key'] as String? ?? id,
        name: map['name'] as String? ?? '',
        team: Team.fromValue(map['team'] as String?),
        appearsAsTeam: Team.fromValue(map['appearsAsTeam'] as String?),
        winCondition: WinCondition.fromValue(map['winCondition'] as String?),
        nightAction: map['nightAction'] == null ? null : NightActionType.fromValue(map['nightAction'] as String?),
        actionUses: (map['actionUses'] as num?)?.toInt(),
        displayAsRoleId: map['displayAsRoleId'] as String?,
        voteWeight: (map['voteWeight'] as num?)?.toInt() ?? 1,
        isPublic: map['isPublic'] as bool? ?? false,
        description: map['description'] as String? ?? '',
        imageAsset: map['imageAsset'] as String? ?? '',
        minPlayers: (map['minPlayers'] as num?)?.toInt() ?? 5,
        isActive: map['isActive'] as bool? ?? true,
        createdBy: map['createdBy'] as String?,
        createdAt: _date(map['createdAt']),
        updatedAt: _date(map['updatedAt']),
      );

  factory GameRole.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      GameRole.fromMap(doc.data() ?? const {}, doc.id);

  Map<String, dynamic> toMap() => {
        'key': key,
        'name': name,
        'team': team.value,
        'appearsAsTeam': appearsAsTeam.value,
        'winCondition': winCondition.value,
        'nightAction': nightAction?.value,
        'actionUses': actionUses,
        'displayAsRoleId': displayAsRoleId,
        'voteWeight': voteWeight,
        'isPublic': isPublic,
        'description': description,
        'imageAsset': imageAsset,
        'minPlayers': minPlayers,
        'isActive': isActive,
        'createdBy': createdBy,
        'createdAt': createdAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(createdAt!),
        'updatedAt': updatedAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(updatedAt!),
      };

  GameRole copyWith({
    String? key,
    String? name,
    Team? team,
    Team? appearsAsTeam,
    WinCondition? winCondition,
    NightActionType? nightAction,
    int? actionUses,
    String? displayAsRoleId,
    int? voteWeight,
    bool? isPublic,
    String? description,
    String? imageAsset,
    int? minPlayers,
    bool? isActive,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      GameRole(
        key: key ?? this.key,
        name: name ?? this.name,
        team: team ?? this.team,
        appearsAsTeam: appearsAsTeam ?? this.appearsAsTeam,
        winCondition: winCondition ?? this.winCondition,
        nightAction: nightAction ?? this.nightAction,
        actionUses: actionUses ?? this.actionUses,
        displayAsRoleId: displayAsRoleId ?? this.displayAsRoleId,
        voteWeight: voteWeight ?? this.voteWeight,
        isPublic: isPublic ?? this.isPublic,
        description: description ?? this.description,
        imageAsset: imageAsset ?? this.imageAsset,
        minPlayers: minPlayers ?? this.minPlayers,
        isActive: isActive ?? this.isActive,
        createdBy: createdBy ?? this.createdBy,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  static DateTime? _date(Object? v) =>
      v is Timestamp ? v.toDate() : (v is DateTime ? v : null);
}
