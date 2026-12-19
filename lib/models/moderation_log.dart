// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md
import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

/// 25 · moderation_logs/{logId}
class ModerationLog {
  const ModerationLog({
    required this.id,
    required this.actorId,
    required this.targetUserId,
    required this.action,
    required this.reason,
    this.reportId,
    this.oldValue,
    this.newValue,
    this.createdAt,
  });

  /// Firestore doküman kimliği (dokümanın içinde saklanmaz).
  final String id;
  final String actorId;
  final String targetUserId;
  final ModerationActionType action;
  final String reason;
  final String? reportId;
  final String? oldValue;
  final String? newValue;
  final DateTime? createdAt;

  factory ModerationLog.fromMap(Map<String, dynamic> map, String id) => ModerationLog(
        id: id,
        actorId: map['actorId'] as String? ?? '',
        targetUserId: map['targetUserId'] as String? ?? '',
        action: ModerationActionType.fromValue(map['action'] as String?),
        reason: map['reason'] as String? ?? '',
        reportId: map['reportId'] as String?,
        oldValue: map['oldValue'] as String?,
        newValue: map['newValue'] as String?,
        createdAt: _date(map['createdAt']),
      );

  factory ModerationLog.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      ModerationLog.fromMap(doc.data() ?? const {}, doc.id);

  Map<String, dynamic> toMap() => {
        'actorId': actorId,
        'targetUserId': targetUserId,
        'action': action.value,
        'reason': reason,
        'reportId': reportId,
        'oldValue': oldValue,
        'newValue': newValue,
        'createdAt': createdAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(createdAt!),
      };

  ModerationLog copyWith({
    String? actorId,
    String? targetUserId,
    ModerationActionType? action,
    String? reason,
    String? reportId,
    String? oldValue,
    String? newValue,
    DateTime? createdAt,
  }) =>
      ModerationLog(
        id: id,
        actorId: actorId ?? this.actorId,
        targetUserId: targetUserId ?? this.targetUserId,
        action: action ?? this.action,
        reason: reason ?? this.reason,
        reportId: reportId ?? this.reportId,
        oldValue: oldValue ?? this.oldValue,
        newValue: newValue ?? this.newValue,
        createdAt: createdAt ?? this.createdAt,
      );

  static DateTime? _date(Object? v) =>
      v is Timestamp ? v.toDate() : (v is DateTime ? v : null);
}
