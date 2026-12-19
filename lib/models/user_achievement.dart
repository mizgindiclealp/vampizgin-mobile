// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md
import 'package:cloud_firestore/cloud_firestore.dart';

/// 19 · users/{uid}/achievements/{achievementId}
class UserAchievement {
  const UserAchievement({
    required this.achievementId,
    this.earnedAt,
    this.gameId,
  });

  final String achievementId;
  final DateTime? earnedAt;
  final String? gameId;

  factory UserAchievement.fromMap(Map<String, dynamic> map, String id) => UserAchievement(
        achievementId: map['achievementId'] as String? ?? id,
        earnedAt: _date(map['earnedAt']),
        gameId: map['gameId'] as String?,
      );

  factory UserAchievement.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      UserAchievement.fromMap(doc.data() ?? const {}, doc.id);

  Map<String, dynamic> toMap() => {
        'achievementId': achievementId,
        'earnedAt': earnedAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(earnedAt!),
        'gameId': gameId,
      };

  UserAchievement copyWith({
    String? achievementId,
    DateTime? earnedAt,
    String? gameId,
  }) =>
      UserAchievement(
        achievementId: achievementId ?? this.achievementId,
        earnedAt: earnedAt ?? this.earnedAt,
        gameId: gameId ?? this.gameId,
      );

  static DateTime? _date(Object? v) =>
      v is Timestamp ? v.toDate() : (v is DateTime ? v : null);
}
