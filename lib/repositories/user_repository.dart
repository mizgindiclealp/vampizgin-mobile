// Uygulandı: prompts/04 (oturum), 08 (vitrin), 09 (profil, ayarlar, arama)
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_exception.dart';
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

  /// FR-ADMIN-01 – yönetim listesi (kullanıcı adına göre)
  Stream<List<AppUser>> watchAllUsers({int limit = 300});
}

class FirestoreUserRepository implements UserRepository {
  FirestoreUserRepository(this.fs);

  final FirestoreService fs;

  @override
  Stream<AppUser?> watchUser(String uid) =>
      fs.users.doc(uid).snapshots().map((d) => d.exists ? AppUser.fromDoc(d) : null);

  @override
  Future<AppUser?> getUser(String uid) => guard(() async {
        final d = await fs.users.doc(uid).get();
        return d.exists ? AppUser.fromDoc(d) : null;
      });

  @override
  Future<bool> isUsernameTaken(String username) => guard(() async {
        final q = await fs.users
            .where('username', isEqualTo: username.trim().toLowerCase())
            .limit(1)
            .get();
        return q.docs.isNotEmpty;
      });

  @override
  Future<void> updateProfile(String uid, {String? displayName, String? bio, String? avatarId}) =>
      guard(() async {
        final user = {
          'displayName': ?displayName,
          'bio': ?bio,
          'avatarId': ?avatarId,
          'updatedAt': FieldValue.serverTimestamp(),
        };
        // Liderlik tablosundaki görünen ad/avatar da eşitlenir (denormalize alanlar)
        final stats = {'displayName': ?displayName, 'avatarId': ?avatarId, 'updatedAt': FieldValue.serverTimestamp()};
        final b = fs.batch()..update(fs.users.doc(uid), user);
        if (stats.length > 1) b.update(fs.userStats.doc(uid), stats);
        await b.commit();
      });

  @override
  Future<void> updateSettings(String uid, UserSettings settings) => guard(() => fs.users.doc(uid).update({
        'settings': settings.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      }));

  @override
  Future<void> setShowcaseCard(String uid, String? cardId) => guard(() => fs.users.doc(uid).update({
        'showcaseCardId': cardId,
        'updatedAt': FieldValue.serverTimestamp(),
      }));

  @override
  Future<List<AppUser>> searchByUsername(String prefix, {int limit = 20}) => guard(() async {
        final p = prefix.trim().toLowerCase();
        if (p.isEmpty) return const [];
        final q = await fs.users
            .orderBy('username')
            .startAt([p])
            .endAt(['$p\uf8ff'])
            .limit(limit)
            .get();
        return q.docs.map(AppUser.fromDoc).toList();
      });

  @override
  Stream<List<AppUser>> watchAllUsers({int limit = 300}) => fs.users
      .orderBy('username')
      .limit(limit)
      .snapshots()
      .map((q) => q.docs.map(AppUser.fromDoc).toList());
}

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => FirestoreUserRepository(ref.watch(firestoreServiceProvider)),
);
