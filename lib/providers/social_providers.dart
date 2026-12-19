import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../repositories/achievement_repository.dart';
import '../repositories/notification_repository.dart';
import '../repositories/social_repository.dart';
import '../repositories/stats_repository.dart';
import '../repositories/user_repository.dart';
import 'auth_providers.dart';

/// 'me' → oturumdaki kullanıcının uid'si
final resolvedUidProvider = Provider.family<String?, String>((ref, uid) =>
    uid == 'me' ? ref.watch(currentUserProvider).value?.uid : uid);

final userProvider = StreamProvider.autoDispose.family<AppUser?, String>((ref, uid) {
  final id = ref.watch(resolvedUidProvider(uid));
  if (id == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchUser(id);
});

final statsProvider = StreamProvider.autoDispose.family<UserStats?, String>((ref, uid) {
  final id = ref.watch(resolvedUidProvider(uid));
  if (id == null) return Stream.value(null);
  return ref.watch(statsRepositoryProvider).watchStats(id);
});

final achievementsProvider = StreamProvider<List<Achievement>>(
  (ref) => ref.watch(achievementRepositoryProvider).watchAchievements(),
);

final userAchievementsProvider = StreamProvider.autoDispose.family<List<UserAchievement>, String>((ref, uid) {
  final id = ref.watch(resolvedUidProvider(uid));
  if (id == null) return Stream.value(const []);
  return ref.watch(achievementRepositoryProvider).watchUserAchievements(id);
});

/// Liderlik: 'seasonXp' | 'xp' | 'wins'
final leaderboardProvider = FutureProvider.autoDispose.family<List<UserStats>, String>(
  (ref, orderBy) => ref.watch(statsRepositoryProvider).leaderboard(orderBy: orderBy),
);

final historyProvider = FutureProvider.autoDispose<List<Game>>((ref) {
  final uid = ref.watch(currentUserProvider).value?.uid;
  if (uid == null) return Future.value(const []);
  return ref.watch(statsRepositoryProvider).myGameHistory(uid, limit: 30);
});

final friendshipsProvider = StreamProvider.autoDispose<List<Friendship>>((ref) {
  final uid = ref.watch(currentUserProvider).value?.uid;
  if (uid == null) return Stream.value(const []);
  return ref.watch(socialRepositoryProvider).watchFriendships(uid);
});

final notificationsProvider = StreamProvider.autoDispose<List<AppNotification>>((ref) {
  final uid = ref.watch(currentUserProvider).value?.uid;
  if (uid == null) return Stream.value(const []);
  return ref.watch(notificationRepositoryProvider).watchNotifications(uid);
});

/// FR-NOTIF-03 – ana sayfa zil rozeti
final unreadCountProvider = StreamProvider.autoDispose<int>((ref) {
  final uid = ref.watch(currentUserProvider).value?.uid;
  if (uid == null) return Stream.value(0);
  return ref.watch(notificationRepositoryProvider).watchUnreadCount(uid);
});
