// Kısmen uygulandı: watchStats (prompts/06). Kalanlar: prompts/09, 10
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../services/firestore_service.dart';

/// İstatistik, liderlik, sezon
/// Gereksinimler ve davranış: docs/modules/ · Uygulama: docs/prompts/09-social.md, 10-admin.md
abstract interface class StatsRepository {
  /// FR-SOCIAL-02
  Stream<UserStats?> watchStats(String uid);

  /// FR-SOCIAL-04
  Future<List<UserStats>> leaderboard({required String orderBy, String? seasonId, int limit = 50});

  /// FR-SOCIAL-03
  Future<List<Game>> myGameHistory(String uid, {int limit = 20, Game? startAfter});

  /// FR-ADMIN-11
  Stream<Season?> watchActiveSeason();

  /// FR-ADMIN-11
  Future<void> endSeasonAndStartNew({required String actorId, required String newSeasonName});

  /// FR-ADMIN-10
  Future<Map<String, num>> systemSummary();
}

class FirestoreStatsRepository implements StatsRepository {
  FirestoreStatsRepository(this.fs);

  final FirestoreService fs;

  @override
  Stream<UserStats?> watchStats(String uid) =>
      fs.userStats.doc(uid).snapshots().map((d) => d.exists ? UserStats.fromDoc(d) : null);

  @override
  Future<List<UserStats>> leaderboard({required String orderBy, String? seasonId, int limit = 50}) => throw UnimplementedError('FR-SOCIAL-04');

  @override
  Future<List<Game>> myGameHistory(String uid, {int limit = 20, Game? startAfter}) => throw UnimplementedError('FR-SOCIAL-03');

  @override
  Stream<Season?> watchActiveSeason() => throw UnimplementedError('FR-ADMIN-11');

  @override
  Future<void> endSeasonAndStartNew({required String actorId, required String newSeasonName}) => throw UnimplementedError('FR-ADMIN-11');

  @override
  Future<Map<String, num>> systemSummary() => throw UnimplementedError('FR-ADMIN-10');
}

final statsRepositoryProvider = Provider<StatsRepository>(
  (ref) => FirestoreStatsRepository(ref.watch(firestoreServiceProvider)),
);
