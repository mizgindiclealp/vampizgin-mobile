// İSKELET – metot gövdeleri ilgili prompt'ta yazılacak.
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  Stream<List<Friendship>> watchFriendships(String uid) => throw UnimplementedError('FR-SOCIAL-05');

  @override
  Future<void> sendFriendRequest({required String fromUid, required String toUid}) => throw UnimplementedError('FR-SOCIAL-05');

  @override
  Future<void> respondFriendRequest(String friendshipId, {required bool accept}) => throw UnimplementedError('FR-SOCIAL-06');

  @override
  Future<void> removeFriend(String friendshipId) => throw UnimplementedError('FR-SOCIAL-05');
}

final socialRepositoryProvider = Provider<SocialRepository>(
  (ref) => FirestoreSocialRepository(ref.watch(firestoreServiceProvider)),
);
