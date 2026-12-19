// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md
import 'package:cloud_firestore/cloud_firestore.dart';

/// 15 · card_sets/{setId}
class CardSet {
  const CardSet({
    required this.id,
    required this.name,
    required this.description,
    required this.coverAsset,
    this.cardCount = 0,
    this.rewardAchievementId,
    this.isActive = true,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
  });

  /// Firestore doküman kimliği (dokümanın içinde saklanmaz).
  final String id;
  final String name;
  final String description;
  final String coverAsset;
  final int cardCount;
  final String? rewardAchievementId;
  final bool isActive;
  final String? createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory CardSet.fromMap(Map<String, dynamic> map, String id) => CardSet(
        id: id,
        name: map['name'] as String? ?? '',
        description: map['description'] as String? ?? '',
        coverAsset: map['coverAsset'] as String? ?? '',
        cardCount: (map['cardCount'] as num?)?.toInt() ?? 0,
        rewardAchievementId: map['rewardAchievementId'] as String?,
        isActive: map['isActive'] as bool? ?? true,
        createdBy: map['createdBy'] as String?,
        createdAt: _date(map['createdAt']),
        updatedAt: _date(map['updatedAt']),
      );

  factory CardSet.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      CardSet.fromMap(doc.data() ?? const {}, doc.id);

  Map<String, dynamic> toMap() => {
        'name': name,
        'description': description,
        'coverAsset': coverAsset,
        'cardCount': cardCount,
        'rewardAchievementId': rewardAchievementId,
        'isActive': isActive,
        'createdBy': createdBy,
        'createdAt': createdAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(createdAt!),
        'updatedAt': updatedAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(updatedAt!),
      };

  CardSet copyWith({
    String? name,
    String? description,
    String? coverAsset,
    int? cardCount,
    String? rewardAchievementId,
    bool? isActive,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      CardSet(
        id: id,
        name: name ?? this.name,
        description: description ?? this.description,
        coverAsset: coverAsset ?? this.coverAsset,
        cardCount: cardCount ?? this.cardCount,
        rewardAchievementId: rewardAchievementId ?? this.rewardAchievementId,
        isActive: isActive ?? this.isActive,
        createdBy: createdBy ?? this.createdBy,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  static DateTime? _date(Object? v) =>
      v is Timestamp ? v.toDate() : (v is DateTime ? v : null);
}
