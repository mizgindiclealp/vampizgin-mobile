// İSKELET – metot gövdeleri ilgili prompt'ta yazılacak.
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  Stream<List<AppNotification>> watchNotifications(String uid) => throw UnimplementedError('FR-NOTIF-01');

  @override
  Stream<int> watchUnreadCount(String uid) => throw UnimplementedError('FR-NOTIF-03');

  @override
  Future<void> markRead(String uid, String notificationId) => throw UnimplementedError('FR-NOTIF-02');

  @override
  Future<void> markAllRead(String uid) => throw UnimplementedError('FR-NOTIF-02');

  @override
  Future<void> delete(String uid, String notificationId) => throw UnimplementedError('FR-NOTIF-01');

  @override
  Future<void> send(String toUid, AppNotification notification) => throw UnimplementedError('FR-NOTIF-04');
}

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => FirestoreNotificationRepository(ref.watch(firestoreServiceProvider)),
);
