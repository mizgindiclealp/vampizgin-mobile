// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md
import 'package:cloud_firestore/cloud_firestore.dart';

/// 11 · games/{gameId}/votes/{day_uid}
class Vote {
  const Vote({
    required this.id,
    required this.dayNumber,
    required this.voterId,
    this.targetId,
    this.weight = 1,
    this.createdAt,
  });

  /// Firestore doküman kimliği (dokümanın içinde saklanmaz).
  final String id;
  final int dayNumber;
  final String voterId;
  final String? targetId;
  final int weight;
  final DateTime? createdAt;

  factory Vote.fromMap(Map<String, dynamic> map, String id) => Vote(
        id: id,
        dayNumber: (map['dayNumber'] as num?)?.toInt() ?? 0,
        voterId: map['voterId'] as String? ?? '',
        targetId: map['targetId'] as String?,
        weight: (map['weight'] as num?)?.toInt() ?? 1,
        createdAt: _date(map['createdAt']),
      );

  factory Vote.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Vote.fromMap(doc.data() ?? const {}, doc.id);

  Map<String, dynamic> toMap() => {
        'dayNumber': dayNumber,
        'voterId': voterId,
        'targetId': targetId,
        'weight': weight,
        'createdAt': createdAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(createdAt!),
      };

  Vote copyWith({
    int? dayNumber,
    String? voterId,
    String? targetId,
    int? weight,
    DateTime? createdAt,
  }) =>
      Vote(
        id: id,
        dayNumber: dayNumber ?? this.dayNumber,
        voterId: voterId ?? this.voterId,
        targetId: targetId ?? this.targetId,
        weight: weight ?? this.weight,
        createdAt: createdAt ?? this.createdAt,
      );

  static DateTime? _date(Object? v) =>
      v is Timestamp ? v.toDate() : (v is DateTime ? v : null);
}
