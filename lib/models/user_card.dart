// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md
import 'package:cloud_firestore/cloud_firestore.dart';

/// 17 · users/{uid}/cards/{cardId}
class UserCard {
  const UserCard({
    required this.cardId,
    this.count = 1,
    this.firstEarnedAt,
    this.lastEarnedAt,
    required this.lastGameId,
    this.isNew = true,
  });

  final String cardId;
  final int count;
  final DateTime? firstEarnedAt;
  final DateTime? lastEarnedAt;
  final String lastGameId;
  final bool isNew;

  factory UserCard.fromMap(Map<String, dynamic> map, String id) => UserCard(
        cardId: map['cardId'] as String? ?? id,
        count: (map['count'] as num?)?.toInt() ?? 1,
        firstEarnedAt: _date(map['firstEarnedAt']),
        lastEarnedAt: _date(map['lastEarnedAt']),
        lastGameId: map['lastGameId'] as String? ?? '',
        isNew: map['isNew'] as bool? ?? true,
      );

  factory UserCard.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      UserCard.fromMap(doc.data() ?? const {}, doc.id);

  Map<String, dynamic> toMap() => {
        'cardId': cardId,
        'count': count,
        'firstEarnedAt': firstEarnedAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(firstEarnedAt!),
        'lastEarnedAt': lastEarnedAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(lastEarnedAt!),
        'lastGameId': lastGameId,
        'isNew': isNew,
      };

  UserCard copyWith({
    String? cardId,
    int? count,
    DateTime? firstEarnedAt,
    DateTime? lastEarnedAt,
    String? lastGameId,
    bool? isNew,
  }) =>
      UserCard(
        cardId: cardId ?? this.cardId,
        count: count ?? this.count,
        firstEarnedAt: firstEarnedAt ?? this.firstEarnedAt,
        lastEarnedAt: lastEarnedAt ?? this.lastEarnedAt,
        lastGameId: lastGameId ?? this.lastGameId,
        isNew: isNew ?? this.isNew,
      );

  static DateTime? _date(Object? v) =>
      v is Timestamp ? v.toDate() : (v is DateTime ? v : null);
}
