// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md
import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

/// 10 · games/{gameId}/night_actions/{day_uid}
class NightAction {
  const NightAction({
    required this.id,
    required this.dayNumber,
    required this.actorId,
    required this.actionType,
    required this.targetId,
    this.text,
    this.createdAt,
  });

  /// Firestore doküman kimliği (dokümanın içinde saklanmaz).
  final String id;
  final int dayNumber;
  final String actorId;
  final NightActionType actionType;
  final String targetId;
  final String? text;
  final DateTime? createdAt;

  factory NightAction.fromMap(Map<String, dynamic> map, String id) => NightAction(
        id: id,
        dayNumber: (map['dayNumber'] as num?)?.toInt() ?? 0,
        actorId: map['actorId'] as String? ?? '',
        actionType: NightActionType.fromValue(map['actionType'] as String?),
        targetId: map['targetId'] as String? ?? '',
        text: map['text'] as String?,
        createdAt: _date(map['createdAt']),
      );

  factory NightAction.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      NightAction.fromMap(doc.data() ?? const {}, doc.id);

  Map<String, dynamic> toMap() => {
        'dayNumber': dayNumber,
        'actorId': actorId,
        'actionType': actionType.value,
        'targetId': targetId,
        'text': text,
        'createdAt': createdAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(createdAt!),
      };

  NightAction copyWith({
    int? dayNumber,
    String? actorId,
    NightActionType? actionType,
    String? targetId,
    String? text,
    DateTime? createdAt,
  }) =>
      NightAction(
        id: id,
        dayNumber: dayNumber ?? this.dayNumber,
        actorId: actorId ?? this.actorId,
        actionType: actionType ?? this.actionType,
        targetId: targetId ?? this.targetId,
        text: text ?? this.text,
        createdAt: createdAt ?? this.createdAt,
      );

  static DateTime? _date(Object? v) =>
      v is Timestamp ? v.toDate() : (v is DateTime ? v : null);
}
