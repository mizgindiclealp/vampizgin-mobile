// Uygulandı: prompts/09
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_exception.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';

/// Uygulama içi bildirimler
/// Gereksinimler ve davranış: docs/modules/ · Uygulama: docs/prompts/09-social.md
abstract interface class NotificationRepository {
  /// FR-NOTIF-01
  Stream<List<AppNotification>> watchNotifications(String uid);

  /// FR-NOTIF-03
  Stream<int> watchUnreadCount(String uid);

  /// FR-NOTIF-02
  Future<void> markRead(String uid, String notificationId);

  /// FR-NOTIF-02
  Future<void> markAllRead(String uid);

  /// FR-NOTIF-01
  Future<void> delete(String uid, String notificationId);

  /// FR-NOTIF-04
  Future<void> send(String toUid, AppNotification notification);
}

class FirestoreNotificationRepository implements NotificationRepository {
  FirestoreNotificationRepository(this.fs);

  final FirestoreService fs;

  @override
  Stream<List<AppNotification>> watchNotifications(String uid) => fs
      .notifications(uid)
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map((q) => q.docs.map(AppNotification.fromDoc).toList());

  @override
  Stream<int> watchUnreadCount(String uid) =>
      fs.notifications(uid).where('isRead', isEqualTo: false).snapshots().map((q) => q.size);

  @override
  Future<void> markRead(String uid, String notificationId) =>
      guard(() => fs.notifications(uid).doc(notificationId).update({'isRead': true}));

  @override
  Future<void> markAllRead(String uid) => guard(() async {
        final q = await fs.notifications(uid).where('isRead', isEqualTo: false).get();
        if (q.docs.isEmpty) return;
        final b = fs.batch();
        for (final d in q.docs) {
          b.update(d.reference, {'isRead': true});
        }
        await b.commit();
      });

  @override
  Future<void> delete(String uid, String notificationId) =>
      guard(() => fs.notifications(uid).doc(notificationId).delete());

  @override
  Future<void> send(String toUid, AppNotification notification) =>
      guard(() => fs.notifications(toUid).add(notification.toMap()));
}

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => FirestoreNotificationRepository(ref.watch(firestoreServiceProvider)),
);
