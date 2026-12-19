// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/theme/app_colors.dart';
import 'enums.dart';

/// 16 · cards/{cardId}
class GameCard {
  const GameCard({
    required this.id,
    required this.name,
    required this.lore,
    required this.setId,
    required this.rarity,
    required this.awardRule,
    this.dropChance,
    required this.imageAsset,
    this.relatedGameRoleId,
    this.isActive = true,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
  });

  /// Firestore doküman kimliği (dokümanın içinde saklanmaz).
  final String id;
  final String name;
  final String lore;
  final String setId;
  final Rarity rarity;
  final AwardRule awardRule;
  final double? dropChance;
  final String imageAsset;
  final String? relatedGameRoleId;
  final bool isActive;
  final String? createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory GameCard.fromMap(Map<String, dynamic> map, String id) => GameCard(
        id: id,
        name: map['name'] as String? ?? '',
        lore: map['lore'] as String? ?? '',
        setId: map['setId'] as String? ?? '',
        rarity: Rarity.fromValue(map['rarity'] as String?),
        awardRule: AwardRule.fromValue(map['awardRule'] as String?),
        dropChance: (map['dropChance'] as num?)?.toDouble(),
        imageAsset: map['imageAsset'] as String? ?? '',
        relatedGameRoleId: map['relatedGameRoleId'] as String?,
        isActive: map['isActive'] as bool? ?? true,
        createdBy: map['createdBy'] as String?,
        createdAt: _date(map['createdAt']),
        updatedAt: _date(map['updatedAt']),
      );

  factory GameCard.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      GameCard.fromMap(doc.data() ?? const {}, doc.id);

  Map<String, dynamic> toMap() => {
        'name': name,
        'lore': lore,
        'setId': setId,
        'rarity': rarity.value,
        'awardRule': awardRule.value,
        'dropChance': dropChance,
        'imageAsset': imageAsset,
        'relatedGameRoleId': relatedGameRoleId,
        'isActive': isActive,
        'createdBy': createdBy,
        'createdAt': createdAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(createdAt!),
        'updatedAt': updatedAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(updatedAt!),
      };

  GameCard copyWith({
    String? name,
    String? lore,
    String? setId,
    Rarity? rarity,
    AwardRule? awardRule,
    double? dropChance,
    String? imageAsset,
    String? relatedGameRoleId,
    bool? isActive,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      GameCard(
        id: id,
        name: name ?? this.name,
        lore: lore ?? this.lore,
        setId: setId ?? this.setId,
        rarity: rarity ?? this.rarity,
        awardRule: awardRule ?? this.awardRule,
        dropChance: dropChance ?? this.dropChance,
        imageAsset: imageAsset ?? this.imageAsset,
        relatedGameRoleId: relatedGameRoleId ?? this.relatedGameRoleId,
        isActive: isActive ?? this.isActive,
        createdBy: createdBy ?? this.createdBy,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  static DateTime? _date(Object? v) =>
      v is Timestamp ? v.toDate() : (v is DateTime ? v : null);
}
