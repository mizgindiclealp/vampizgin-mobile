// Kısmen uygulandı: okuma (prompts/09). Kalan: saveAchievement → prompts/10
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
  Stream<List<Achievement>> watchAchievements() =>
      fs.achievements.snapshots().map((q) => q.docs.map(Achievement.fromDoc).toList());

  @override
  Stream<List<UserAchievement>> watchUserAchievements(String uid) =>
      fs.userAchievements(uid).snapshots().map((q) => q.docs.map(UserAchievement.fromDoc).toList());

  @override
  Future<void> saveAchievement(Achievement achievement) => throw UnimplementedError('FR-ADMIN-07');
}

final achievementRepositoryProvider = Provider<AchievementRepository>(
  (ref) => FirestoreAchievementRepository(ref.watch(firestoreServiceProvider)),
);
