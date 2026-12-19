// Uygulandı: prompts/09, 10
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_exception.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';

/// Şikâyet ve moderasyon
/// Gereksinimler ve davranış: docs/modules/ · Uygulama: docs/prompts/09-social.md, 10-admin.md
abstract interface class ReportRepository {
  /// FR-SOCIAL-07
  Future<void> createReport(Report report);

  /// FR-ADMIN-08 – sekme başına bir veya birden çok durum (Kapalı = resolved + dismissed)
  Stream<List<Report>> watchReports(List<ReportStatus> statuses);

  /// FR-ADMIN-08 – şikâyet edilenin geçmiş şikâyet sayısı
  Future<int> countReportsAgainst(String uid);

  /// FR-ADMIN-08
  Future<void> assignToMe(String reportId, String moderatorId);

  /// FR-ADMIN-09 – [action] null ise şikâyet reddedilir (kullanıcıya dokunulmaz).
  /// Askı: [suspendUntil] null ve [action]=suspend → kalıcı.
  Future<void> resolve({
    required Report report,
    required String actorId,
    ModerationActionType? action,
    required String reason,
    DateTime? suspendUntil,
  });

  /// FR-ADMIN-09
  Future<void> unsuspend({required String actorId, required String targetUid, required String reason});

  /// Bir kullanıcı hakkındaki denetim kayıtları (kullanıcı detayı)
  Stream<List<ModerationLog>> watchLogsFor(String uid);
}

class FirestoreReportRepository implements ReportRepository {
  FirestoreReportRepository(this.fs);

  final FirestoreService fs;

  @override
  Future<void> createReport(Report report) => guard(() => fs.reports.add(report.toMap()));

  @override
  Stream<List<Report>> watchReports(List<ReportStatus> statuses) => fs.reports
      .where('status', whereIn: [for (final s in statuses) s.value])
      .limit(100)
      .snapshots()
      .map((q) => q.docs.map(Report.fromDoc).toList()
        ..sort((a, b) => (b.createdAt ?? DateTime(2100)).compareTo(a.createdAt ?? DateTime(2100))));

  @override
  Future<int> countReportsAgainst(String uid) => guard(() async {
        final agg = await fs.reports.where('reportedUserId', isEqualTo: uid).count().get();
        return agg.count ?? 0;
      });

  @override
  Future<void> assignToMe(String reportId, String moderatorId) => guard(() => fs.reports.doc(reportId).update({
        'status': ReportStatus.inReview.value,
        'assignedTo': moderatorId,
        'updatedAt': FieldValue.serverTimestamp(),
      }));

  @override
  Future<void> resolve({
    required Report report,
    required String actorId,
    ModerationActionType? action,
    required String reason,
    DateTime? suspendUntil,
  }) =>
      guard(() {
        // şikâyet + kullanıcı durumu + denetim kaydı + bildirim: TEK batch
        final b = fs.batch();
        b.update(fs.reports.doc(report.id), {
          'status': (action == null ? ReportStatus.dismissed : ReportStatus.resolved).value,
          'assignedTo': actorId,
          'resolution': reason,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        if (action != null) {
          _moderate(b,
              actorId: actorId,
              targetUid: report.reportedUserId,
              action: action,
              reason: reason,
              reportId: report.id,
              suspendUntil: suspendUntil);
        }
        return b.commit();
      });

  @override
  Future<void> unsuspend({required String actorId, required String targetUid, required String reason}) =>
      guard(() {
        final b = fs.batch();
        _moderate(b, actorId: actorId, targetUid: targetUid, action: ModerationActionType.unsuspend, reason: reason);
        return b.commit();
      });

  void _moderate(
    WriteBatch b, {
    required String actorId,
    required String targetUid,
    required ModerationActionType action,
    required String reason,
    String? reportId,
    DateTime? suspendUntil,
  }) {
    final (status, title, body) = switch (action) {
      ModerationActionType.warn => (UserStatus.warned, '⚠️ Uyarı aldın', 'Gerekçe: $reason. Köy kurallarına uymaya devam et.'),
      ModerationActionType.suspend => (
          UserStatus.suspended,
          '⛔ Hesabın askıya alındı',
          suspendUntil == null
              ? 'Gerekçe: $reason. Askı kalıcıdır.'
              : 'Gerekçe: $reason. Bitiş: ${suspendUntil.day}.${suspendUntil.month}.${suspendUntil.year} '
                  '${suspendUntil.hour.toString().padLeft(2, '0')}:${suspendUntil.minute.toString().padLeft(2, '0')}',
        ),
      _ => (UserStatus.active, '✅ Askın kaldırıldı', 'Köye tekrar hoş geldin!'),
    };
    b.update(fs.users.doc(targetUid), {
      'status': status.value,
      'suspendedUntil': action == ModerationActionType.suspend && suspendUntil != null
          ? Timestamp.fromDate(suspendUntil)
          : null,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    b.set(fs.moderationLogs.doc(), ModerationLog(
      id: '',
      actorId: actorId,
      targetUserId: targetUid,
      action: action,
      reason: reason,
      reportId: reportId,
      newValue: action == ModerationActionType.suspend ? (suspendUntil?.toIso8601String() ?? 'permanent') : status.value,
    ).toMap());
    b.set(fs.notifications(targetUid).doc(), AppNotification(
      id: '',
      type: NotificationType.moderation,
      title: title,
      body: body,
    ).toMap());
  }

  @override
  Stream<List<ModerationLog>> watchLogsFor(String uid) => fs.moderationLogs
      .where('targetUserId', isEqualTo: uid)
      .limit(50)
      .snapshots()
      .map((q) => q.docs.map(ModerationLog.fromDoc).toList()
        ..sort((a, b) => (b.createdAt ?? DateTime(2100)).compareTo(a.createdAt ?? DateTime(2100))));
}

final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => FirestoreReportRepository(ref.watch(firestoreServiceProvider)),
);
