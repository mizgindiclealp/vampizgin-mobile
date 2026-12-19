// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md
import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';
import 'user_settings.dart';

/// 1 · users/{uid}
class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.username,
    required this.displayName,
    this.avatarId = 'avatar_1',
    this.bio,
    required this.role,
    required this.status,
    this.suspendedUntil,
    this.showcaseCardId,
    this.settings = const UserSettings(),
    this.createdAt,
    this.updatedAt,
  });

  final String uid;
  final String email;
  final String username;
  final String displayName;
  final String avatarId;
  final String? bio;
  final SystemRole role;
  final UserStatus status;
  final DateTime? suspendedUntil;
  final String? showcaseCardId;
  final UserSettings settings;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory AppUser.fromMap(Map<String, dynamic> map, String id) => AppUser(
        uid: map['uid'] as String? ?? id,
        email: map['email'] as String? ?? '',
        username: map['username'] as String? ?? '',
        displayName: map['displayName'] as String? ?? '',
        avatarId: map['avatarId'] as String? ?? 'avatar_1',
        bio: map['bio'] as String?,
        role: SystemRole.fromValue(map['role'] as String?),
        status: UserStatus.fromValue(map['status'] as String?),
        suspendedUntil: _date(map['suspendedUntil']),
        showcaseCardId: map['showcaseCardId'] as String?,
        settings: UserSettings.fromMap(Map<String, dynamic>.from(map['settings'] as Map? ?? const {})),
        createdAt: _date(map['createdAt']),
        updatedAt: _date(map['updatedAt']),
      );

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      AppUser.fromMap(doc.data() ?? const {}, doc.id);

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'email': email,
        'username': username,
        'displayName': displayName,
        'avatarId': avatarId,
        'bio': bio,
        'role': role.value,
        'status': status.value,
        'suspendedUntil': suspendedUntil == null ? null : Timestamp.fromDate(suspendedUntil!),
        'showcaseCardId': showcaseCardId,
        'settings': settings.toMap(),
        'createdAt': createdAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(createdAt!),
        'updatedAt': updatedAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(updatedAt!),
      };

  AppUser copyWith({
    String? uid,
    String? email,
    String? username,
    String? displayName,
    String? avatarId,
    String? bio,
    SystemRole? role,
    UserStatus? status,
    DateTime? suspendedUntil,
    String? showcaseCardId,
    UserSettings? settings,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      AppUser(
        uid: uid ?? this.uid,
        email: email ?? this.email,
        username: username ?? this.username,
        displayName: displayName ?? this.displayName,
        avatarId: avatarId ?? this.avatarId,
        bio: bio ?? this.bio,
        role: role ?? this.role,
        status: status ?? this.status,
        suspendedUntil: suspendedUntil ?? this.suspendedUntil,
        showcaseCardId: showcaseCardId ?? this.showcaseCardId,
        settings: settings ?? this.settings,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  static DateTime? _date(Object? v) =>
      v is Timestamp ? v.toDate() : (v is DateTime ? v : null);
}
