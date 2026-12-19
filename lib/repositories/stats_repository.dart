// Uygulandı: prompts/06, 09. Kalan: sezon bitirme ve sistem özeti → prompts/10
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_exception.dart';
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
  /// [orderBy]: 'seasonXp' | 'xp' | 'wins'. Sezon sıralaması seasonXp ile yapılır
  /// (sezon sonunda seasonXp sıfırlanır – prompts/10).
  Future<List<UserStats>> leaderboard({required String orderBy, String? seasonId, int limit = 50}) =>
      guard(() async {
        final q = await fs.userStats.orderBy(orderBy, descending: true).limit(limit).get();
        return q.docs.map(UserStats.fromDoc).toList();
      });

  @override
  Future<List<Game>> myGameHistory(String uid, {int limit = 20, Game? startAfter}) => guard(() async {
        var q = fs.games
            .where('playerIds', arrayContains: uid)
            .where('status', isEqualTo: GameStatus.finished.value)
            .orderBy('finishedAt', descending: true)
            .limit(limit);
        if (startAfter?.finishedAt case final t?) q = q.startAfter([Timestamp.fromDate(t)]);
        final snap = await q.get();
        return snap.docs.map(Game.fromDoc).toList();
      });

  @override
  Stream<Season?> watchActiveSeason() => fs.seasons
      .where('status', isEqualTo: SeasonStatus.active.value)
      .limit(1)
      .snapshots()
      .map((q) => q.docs.isEmpty ? null : Season.fromDoc(q.docs.first));

  @override
  Future<void> endSeasonAndStartNew({required String actorId, required String newSeasonName}) => throw UnimplementedError('FR-ADMIN-11');

  @override
  Future<Map<String, num>> systemSummary() => throw UnimplementedError('FR-ADMIN-10');
}

final statsRepositoryProvider = Provider<StatsRepository>(
  (ref) => FirestoreStatsRepository(ref.watch(firestoreServiceProvider)),
);
