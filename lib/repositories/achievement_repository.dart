// İSKELET – metot gövdeleri ilgili prompt'ta yazılacak.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../services/firestore_service.dart';

/// Başarımlar
/// Gereksinimler ve davranış: docs/modules/ · Uygulama: docs/prompts/08-card-rewards.md, 10-admin.md
abstract interface class AchievementRepository {
  /// FR-REWARD-07
  Stream<List<Achievement>> watchAchievements();

  /// FR-SOCIAL-02
  Stream<List<UserAchievement>> watchUserAchievements(String uid);

  /// FR-ADMIN-07
  Future<void> saveAchievement(Achievement achievement);
}

class FirestoreAchievementRepository implements AchievementRepository {
  FirestoreAchievementRepository(this.fs);

  final FirestoreService fs;

  @override
  Stream<List<Achievement>> watchAchievements() => throw UnimplementedError('FR-REWARD-07');

  @override
  Stream<List<UserAchievement>> watchUserAchievements(String uid) => throw UnimplementedError('FR-SOCIAL-02');

  @override
  Future<void> saveAchievement(Achievement achievement) => throw UnimplementedError('FR-ADMIN-07');
}

final achievementRepositoryProvider = Provider<AchievementRepository>(
  (ref) => FirestoreAchievementRepository(ref.watch(firestoreServiceProvider)),
);
