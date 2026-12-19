// Kısmen uygulandı: createReport (prompts/09). Kalanlar: prompts/10
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_exception.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';

/// Şikâyet ve moderasyon
/// Gereksinimler ve davranış: docs/modules/ · Uygulama: docs/prompts/09-social.md, 10-admin.md
abstract interface class ReportRepository {
  /// FR-SOCIAL-07
  Future<void> createReport(Report report);

  /// FR-ADMIN-08
  Stream<List<Report>> watchReports(ReportStatus status);

  /// FR-ADMIN-08
  Future<void> assignToMe(String reportId, String moderatorId);

  /// FR-ADMIN-09
  Future<void> resolve({required String reportId, required String actorId, required ModerationActionType action, required String reason, DateTime? suspendUntil});

  /// FR-ADMIN-09
  Future<void> unsuspend({required String actorId, required String targetUid, required String reason});
}

class FirestoreReportRepository implements ReportRepository {
  FirestoreReportRepository(this.fs);

  final FirestoreService fs;

  @override
  Future<void> createReport(Report report) => guard(() => fs.reports.add(report.toMap()));

  @override
  Stream<List<Report>> watchReports(ReportStatus status) => throw UnimplementedError('FR-ADMIN-08');

  @override
  Future<void> assignToMe(String reportId, String moderatorId) => throw UnimplementedError('FR-ADMIN-08');

  @override
  Future<void> resolve({required String reportId, required String actorId, required ModerationActionType action, required String reason, DateTime? suspendUntil}) => throw UnimplementedError('FR-ADMIN-09');

  @override
  Future<void> unsuspend({required String actorId, required String targetUid, required String reason}) => throw UnimplementedError('FR-ADMIN-09');
}

final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => FirestoreReportRepository(ref.watch(firestoreServiceProvider)),
);
