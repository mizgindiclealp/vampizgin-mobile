// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md
import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

/// 22 · friendships/{uidA_uidB}
class Friendship {
  const Friendship({
    required this.id,
    this.userIds = const [],
    required this.requesterId,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  /// Firestore doküman kimliği (dokümanın içinde saklanmaz).
  final String id;
  final List<String> userIds;
  final String requesterId;
  final FriendshipStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Friendship.fromMap(Map<String, dynamic> map, String id) => Friendship(
        id: id,
        userIds: List<String>.from(map['userIds'] as List? ?? const []),
        requesterId: map['requesterId'] as String? ?? '',
        status: FriendshipStatus.fromValue(map['status'] as String?),
        createdAt: _date(map['createdAt']),
        updatedAt: _date(map['updatedAt']),
      );

  factory Friendship.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Friendship.fromMap(doc.data() ?? const {}, doc.id);

  Map<String, dynamic> toMap() => {
        'userIds': userIds,
        'requesterId': requesterId,
        'status': status.value,
        'createdAt': createdAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(createdAt!),
        'updatedAt': updatedAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(updatedAt!),
      };

  Friendship copyWith({
    List<String>? userIds,
    String? requesterId,
    FriendshipStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      Friendship(
        id: id,
        userIds: userIds ?? this.userIds,
        requesterId: requesterId ?? this.requesterId,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  static DateTime? _date(Object? v) =>
      v is Timestamp ? v.toDate() : (v is DateTime ? v : null);
}
