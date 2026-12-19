// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md
import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

/// 24 · reports/{reportId}
class Report {
  const Report({
    required this.id,
    required this.reporterId,
    required this.reportedUserId,
    this.gameId,
    required this.reason,
    required this.description,
    required this.status,
    this.assignedTo,
    this.resolution,
    this.createdAt,
    this.updatedAt,
  });

  /// Firestore doküman kimliği (dokümanın içinde saklanmaz).
  final String id;
  final String reporterId;
  final String reportedUserId;
  final String? gameId;
  final ReportReason reason;
  final String description;
  final ReportStatus status;
  final String? assignedTo;
  final String? resolution;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Report.fromMap(Map<String, dynamic> map, String id) => Report(
        id: id,
        reporterId: map['reporterId'] as String? ?? '',
        reportedUserId: map['reportedUserId'] as String? ?? '',
        gameId: map['gameId'] as String?,
        reason: ReportReason.fromValue(map['reason'] as String?),
        description: map['description'] as String? ?? '',
        status: ReportStatus.fromValue(map['status'] as String?),
        assignedTo: map['assignedTo'] as String?,
        resolution: map['resolution'] as String?,
        createdAt: _date(map['createdAt']),
        updatedAt: _date(map['updatedAt']),
      );

  factory Report.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Report.fromMap(doc.data() ?? const {}, doc.id);

  Map<String, dynamic> toMap() => {
        'reporterId': reporterId,
        'reportedUserId': reportedUserId,
        'gameId': gameId,
        'reason': reason.value,
        'description': description,
        'status': status.value,
        'assignedTo': assignedTo,
        'resolution': resolution,
        'createdAt': createdAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(createdAt!),
        'updatedAt': updatedAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(updatedAt!),
      };

  Report copyWith({
    String? reporterId,
    String? reportedUserId,
    String? gameId,
    ReportReason? reason,
    String? description,
    ReportStatus? status,
    String? assignedTo,
    String? resolution,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      Report(
        id: id,
        reporterId: reporterId ?? this.reporterId,
        reportedUserId: reportedUserId ?? this.reportedUserId,
        gameId: gameId ?? this.gameId,
        reason: reason ?? this.reason,
        description: description ?? this.description,
        status: status ?? this.status,
        assignedTo: assignedTo ?? this.assignedTo,
        resolution: resolution ?? this.resolution,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  static DateTime? _date(Object? v) =>
      v is Timestamp ? v.toDate() : (v is DateTime ? v : null);
}
