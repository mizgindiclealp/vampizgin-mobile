// İSKELET – metot gövdeleri ilgili prompt'ta yazılacak.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../services/firestore_service.dart';

/// Kullanıcı profilleri (users)
/// Gereksinimler ve davranış: docs/modules/ · Uygulama: docs/prompts/04-auth.md, 09-social.md
abstract interface class UserRepository {
  /// FR-AUTH-05
  Stream<AppUser?> watchUser(String uid);

  /// FR-AUTH-03
  Future<AppUser?> getUser(String uid);

  /// FR-AUTH-02
  Future<bool> isUsernameTaken(String username);

  /// FR-SOCIAL-01
  Future<void> updateProfile(String uid, {String? displayName, String? bio, String? avatarId});

  /// FR-SET-01
  Future<void> updateSettings(String uid, UserSettings settings);

  /// FR-CARD-05
  Future<void> setShowcaseCard(String uid, String? cardId);

  /// FR-SOCIAL-05
  Future<List<AppUser>> searchByUsername(String prefix, {int limit = 20});
}

class FirestoreUserRepository implements UserRepository {
  FirestoreUserRepository(this.fs);

  final FirestoreService fs;

  @override
  Stream<AppUser?> watchUser(String uid) => throw UnimplementedError('FR-AUTH-05');

  @override
  Future<AppUser?> getUser(String uid) => throw UnimplementedError('FR-AUTH-03');

  @override
  Future<bool> isUsernameTaken(String username) => throw UnimplementedError('FR-AUTH-02');

  @override
  Future<void> updateProfile(String uid, {String? displayName, String? bio, String? avatarId}) => throw UnimplementedError('FR-SOCIAL-01');

  @override
  Future<void> updateSettings(String uid, UserSettings settings) => throw UnimplementedError('FR-SET-01');

  @override
  Future<void> setShowcaseCard(String uid, String? cardId) => throw UnimplementedError('FR-CARD-05');

  @override
  Future<List<AppUser>> searchByUsername(String prefix, {int limit = 20}) => throw UnimplementedError('FR-SOCIAL-05');
}

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => FirestoreUserRepository(ref.watch(firestoreServiceProvider)),
);
