// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md
import 'package:cloud_firestore/cloud_firestore.dart';

/// 14 · games/{gameId}/mvp_votes/{uid}
class MvpVote {
  const MvpVote({
    required this.voterId,
    required this.targetId,
    this.createdAt,
  });

  final String voterId;
  final String targetId;
  final DateTime? createdAt;

  factory MvpVote.fromMap(Map<String, dynamic> map, String id) => MvpVote(
        voterId: map['voterId'] as String? ?? id,
        targetId: map['targetId'] as String? ?? '',
        createdAt: _date(map['createdAt']),
      );

  factory MvpVote.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      MvpVote.fromMap(doc.data() ?? const {}, doc.id);

  Map<String, dynamic> toMap() => {
        'voterId': voterId,
        'targetId': targetId,
        'createdAt': createdAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(createdAt!),
      };

  MvpVote copyWith({
    String? voterId,
    String? targetId,
    DateTime? createdAt,
  }) =>
      MvpVote(
        voterId: voterId ?? this.voterId,
        targetId: targetId ?? this.targetId,
        createdAt: createdAt ?? this.createdAt,
      );

  static DateTime? _date(Object? v) =>
      v is Timestamp ? v.toDate() : (v is DateTime ? v : null);
}
