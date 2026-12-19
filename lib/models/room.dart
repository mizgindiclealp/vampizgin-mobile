// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md
import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';
import 'room_settings.dart';

/// 5 · rooms/{roomId}
class Room {
  const Room({
    required this.id,
    required this.code,
    required this.narratorId,
    required this.narratorName,
    required this.status,
    this.isPublic = false,
    this.settings = const RoomSettings(),
    this.memberCount = 0,
    this.currentGameId,
    this.createdAt,
    this.updatedAt,
  });

  /// Firestore doküman kimliği (dokümanın içinde saklanmaz).
  final String id;
  final String code;
  final String narratorId;
  final String narratorName;
  final RoomStatus status;
  final bool isPublic;
  final RoomSettings settings;
  final int memberCount;
  final String? currentGameId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Room.fromMap(Map<String, dynamic> map, String id) => Room(
        id: id,
        code: map['code'] as String? ?? '',
        narratorId: map['narratorId'] as String? ?? '',
        narratorName: map['narratorName'] as String? ?? '',
        status: RoomStatus.fromValue(map['status'] as String?),
        isPublic: map['isPublic'] as bool? ?? false,
        settings: RoomSettings.fromMap(Map<String, dynamic>.from(map['settings'] as Map? ?? const {})),
        memberCount: (map['memberCount'] as num?)?.toInt() ?? 0,
        currentGameId: map['currentGameId'] as String?,
        createdAt: _date(map['createdAt']),
        updatedAt: _date(map['updatedAt']),
      );

  factory Room.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Room.fromMap(doc.data() ?? const {}, doc.id);

  Map<String, dynamic> toMap() => {
        'code': code,
        'narratorId': narratorId,
        'narratorName': narratorName,
        'status': status.value,
        'isPublic': isPublic,
        'settings': settings.toMap(),
        'memberCount': memberCount,
        'currentGameId': currentGameId,
        'createdAt': createdAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(createdAt!),
        'updatedAt': updatedAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(updatedAt!),
      };

  Room copyWith({
    String? code,
    String? narratorId,
    String? narratorName,
    RoomStatus? status,
    bool? isPublic,
    RoomSettings? settings,
    int? memberCount,
    String? currentGameId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      Room(
        id: id,
        code: code ?? this.code,
        narratorId: narratorId ?? this.narratorId,
        narratorName: narratorName ?? this.narratorName,
        status: status ?? this.status,
        isPublic: isPublic ?? this.isPublic,
        settings: settings ?? this.settings,
        memberCount: memberCount ?? this.memberCount,
        currentGameId: currentGameId ?? this.currentGameId,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  static DateTime? _date(Object? v) =>
      v is Timestamp ? v.toDate() : (v is DateTime ? v : null);
}
