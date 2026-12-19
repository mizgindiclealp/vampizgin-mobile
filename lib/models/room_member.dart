// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md
import 'package:cloud_firestore/cloud_firestore.dart';

/// 6 · rooms/{roomId}/members/{uid}
class RoomMember {
  const RoomMember({
    required this.uid,
    required this.displayName,
    required this.avatarId,
    this.isReady = false,
    this.joinedAt,
  });

  final String uid;
  final String displayName;
  final String avatarId;
  final bool isReady;
  final DateTime? joinedAt;

  factory RoomMember.fromMap(Map<String, dynamic> map, String id) => RoomMember(
        uid: map['uid'] as String? ?? id,
        displayName: map['displayName'] as String? ?? '',
        avatarId: map['avatarId'] as String? ?? '',
        isReady: map['isReady'] as bool? ?? false,
        joinedAt: _date(map['joinedAt']),
      );

  factory RoomMember.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      RoomMember.fromMap(doc.data() ?? const {}, doc.id);

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'displayName': displayName,
        'avatarId': avatarId,
        'isReady': isReady,
        'joinedAt': joinedAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(joinedAt!),
      };

  RoomMember copyWith({
    String? uid,
    String? displayName,
    String? avatarId,
    bool? isReady,
    DateTime? joinedAt,
  }) =>
      RoomMember(
        uid: uid ?? this.uid,
        displayName: displayName ?? this.displayName,
        avatarId: avatarId ?? this.avatarId,
        isReady: isReady ?? this.isReady,
        joinedAt: joinedAt ?? this.joinedAt,
      );

  static DateTime? _date(Object? v) =>
      v is Timestamp ? v.toDate() : (v is DateTime ? v : null);
}
