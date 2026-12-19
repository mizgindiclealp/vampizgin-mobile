// Uygulandı: prompts/09
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_exception.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';

/// Arkadaşlık
/// Gereksinimler ve davranış: docs/modules/ · Uygulama: docs/prompts/09-social.md
abstract interface class SocialRepository {
  /// FR-SOCIAL-05
  Stream<List<Friendship>> watchFriendships(String uid);

  /// FR-SOCIAL-05
  Future<void> sendFriendRequest({required String fromUid, required String toUid});

  /// FR-SOCIAL-06
  Future<void> respondFriendRequest(String friendshipId, {required bool accept});

  /// FR-SOCIAL-05
  Future<void> removeFriend(String friendshipId);
}

class FirestoreSocialRepository implements SocialRepository {
  FirestoreSocialRepository(this.fs);

  final FirestoreService fs;

  @override
  Stream<List<Friendship>> watchFriendships(String uid) => fs.friendships
      .where('userIds', arrayContains: uid)
      .snapshots()
      .map((q) => q.docs.map(Friendship.fromDoc).toList());

  /// Arkadaşlık kimliği: iki uid'nin alfabetik birleşimi (tekrar isteği önler – docs/04 §4.22)
  static String friendshipId(String a, String b) => (a.compareTo(b) < 0) ? '${a}_$b' : '${b}_$a';

  @override
  Future<void> sendFriendRequest({required String fromUid, required String toUid}) => guard(() async {
        if (fromUid == toUid) throw const AppException('invalid', 'Kendine arkadaşlık isteği gönderemezsin.');
        final id = friendshipId(fromUid, toUid);
        final ref = fs.friendships.doc(id);
        // Doküman zaten varsa kurallar okumaya izin verir (taraflardan biriyiz)
        final existing = await ref.get();
        if (existing.exists) {
          throw const AppException('already-exists', 'Bu kişiyle zaten bir arkadaşlık isteğin var.');
        }
        final from = await fs.users.doc(fromUid).get();
        final name = from.data()?['displayName'] as String? ?? 'Biri';
        final b = fs.batch()
          ..set(ref, Friendship(id: id, userIds: [fromUid, toUid], requesterId: fromUid, status: FriendshipStatus.pending).toMap())
          ..set(
            fs.notifications(toUid).doc(),
            AppNotification(
              id: '',
              type: NotificationType.friendRequest,
              title: '👋 Arkadaşlık isteği',
              body: '$name seni arkadaş olarak eklemek istiyor.',
              data: {'fromUid': fromUid},
            ).toMap(),
          );
        await b.commit();
      });

  @override
  Future<void> respondFriendRequest(String friendshipId, {required bool accept}) => guard(
        () => fs.friendships.doc(friendshipId).update({
          'status': (accept ? FriendshipStatus.accepted : FriendshipStatus.rejected).value,
          'updatedAt': FieldValue.serverTimestamp(),
        }),
      );

  @override
  Future<void> removeFriend(String friendshipId) => guard(() => fs.friendships.doc(friendshipId).delete());
}

final socialRepositoryProvider = Provider<SocialRepository>(
  (ref) => FirestoreSocialRepository(ref.watch(firestoreServiceProvider)),
);
