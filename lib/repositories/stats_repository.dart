// Uygulandı: prompts/06, 09, 10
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

  /// FR-ADMIN-10 – users, games7d, openRooms, openReports (yetki yoksa -1)
  Future<Map<String, num>> systemSummary();

  /// FR-ADMIN-10 – grafikler için son bitmiş oyunlar (istemcide özetlenir)
  Future<List<Game>> recentFinishedGames({int limit = 200});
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
  Future<void> endSeasonAndStartNew({required String actorId, required String newSeasonName}) => guard(() async {
        final now = DateTime.now();
        final active = await fs.seasons.where('status', isEqualTo: SeasonStatus.active.value).get();
        final top = await fs.userStats.orderBy('seasonXp', descending: true).limit(10).get();
        final topPlayers = [
          for (final (i, d) in top.docs.indexed)
            if (((d.data()['seasonXp'] as num?) ?? 0) > 0)
              {
                'rank': i + 1,
                'uid': d.id,
                'displayName': d.data()['displayName'],
                'seasonXp': d.data()['seasonXp'],
              },
        ];
        final allSeasons = await fs.seasons.count().get();
        final newId = 'season_${(allSeasons.count ?? 0) + 1}';

        // 1) eski sezonu arşivle + yenisini aç (tek batch)
        final b = fs.batch();
        for (final d in active.docs) {
          b.update(d.reference, {'status': SeasonStatus.ended.value, 'endsAt': Timestamp.fromDate(now), 'topPlayers': topPlayers});
        }
        b.set(fs.seasons.doc(newId), Season(
          id: newId,
          name: newSeasonName,
          startsAt: now,
          endsAt: now.add(const Duration(days: 90)),
          status: SeasonStatus.active,
        ).toMap());
        await b.commit();

        // 2) sezon puanlarını sıfırla (500'lük batch'ler)
        final toReset = await fs.userStats.where('seasonXp', isGreaterThan: 0).get();
        for (var i = 0; i < toReset.docs.length; i += 450) {
          final rb = fs.batch();
          for (final d in toReset.docs.skip(i).take(450)) {
            rb.update(d.reference, {'seasonXp': 0, 'seasonWins': 0, 'seasonId': newId, 'updatedAt': FieldValue.serverTimestamp()});
          }
          await rb.commit();
        }
      });

  @override
  Future<Map<String, num>> systemSummary() => guard(() async {
        Future<num> countOf(Query<Map<String, dynamic>> q) async {
          try {
            return (await q.count().get()).count ?? 0;
          } on FirebaseException {
            return -1; // ör. moderatör olmayan biri şikâyetleri sayamaz
          }
        }

        final weekAgo = Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 7)));
        final results = await Future.wait([
          countOf(fs.users),
          countOf(fs.games.where('startedAt', isGreaterThanOrEqualTo: weekAgo)),
          countOf(fs.rooms.where('status', isEqualTo: RoomStatus.open.value)),
          countOf(fs.reports.where('status', isEqualTo: ReportStatus.open.value)),
        ]);
        return {'users': results[0], 'games7d': results[1], 'openRooms': results[2], 'openReports': results[3]};
      });

  @override
  Future<List<Game>> recentFinishedGames({int limit = 200}) => guard(() async {
        final q = await fs.games.orderBy('finishedAt', descending: true).limit(limit).get();
        return q.docs.map(Game.fromDoc).where((g) => g.status == GameStatus.finished).toList();
      });
}

final statsRepositoryProvider = Provider<StatsRepository>(
  (ref) => FirestoreStatsRepository(ref.watch(firestoreServiceProvider)),
);
