import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_exception.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';

/// Kayıt verisi – docs/modules/auth.md §4
class RegisterInput {
  const RegisterInput({
    required this.username,
    required this.displayName,
    required this.email,
    required this.password,
    required this.avatarId,
  });

  final String username;
  final String displayName;
  final String email;
  final String password;
  final String avatarId;
}

/// Kimlik doğrulama – docs/modules/auth.md §5
abstract interface class AuthRepository {
  /// FR-AUTH-05 oturum akışı
  Stream<User?> authStateChanges();

  User? get currentUser;

  /// FR-AUTH-01, FR-AUTH-02, FR-AUTH-07
  Future<void> register(RegisterInput input);

  /// FR-AUTH-03
  Future<void> signIn(String email, String password);

  /// FR-AUTH-04
  Future<void> signOut();

  /// FR-AUTH-06
  Future<void> sendPasswordReset(String email);

  /// FR-SET-04 – mevcut şifreyle yeniden doğrulama gerekir.
  Future<void> changePassword(String currentPassword, String newPassword);
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this.auth, this.fs);

  final FirebaseAuth auth;
  final FirestoreService fs;

  @override
  Stream<User?> authStateChanges() => auth.authStateChanges();

  @override
  User? get currentUser => auth.currentUser;

  /// Kayıt sırası (docs/modules/auth.md §4):
  /// 1. Auth kullanıcısı oluştur (kurallar gereği kullanıcı adı sorgusu ancak oturum açıkken yapılabilir)
  /// 2. Kullanıcı adı benzersiz mi?
  /// 3. Batch: users/{uid} (player, active) + user_stats/{uid}
  /// 4. 2. veya 3. adım başarısızsa Auth kullanıcısı silinir.
  @override
  Future<void> register(RegisterInput input) => guard(() async {
        final cred = await auth.createUserWithEmailAndPassword(
          email: input.email.trim(),
          password: input.password,
        );
        final user = cred.user!;
        final username = input.username.trim().toLowerCase();
        try {
          final taken = await fs.users.where('username', isEqualTo: username).limit(1).get();
          if (taken.docs.isNotEmpty) {
            throw const AppException('username-taken', 'Bu kullanıcı adı alınmış.');
          }
          final appUser = AppUser(
            uid: user.uid,
            email: input.email.trim(),
            username: username,
            displayName: input.displayName.trim(),
            avatarId: input.avatarId,
            role: SystemRole.player,
            status: UserStatus.active,
          );
          final stats = UserStats(
            uid: user.uid,
            displayName: appUser.displayName,
            avatarId: appUser.avatarId,
          );
          final batch = fs.batch()
            ..set(fs.users.doc(user.uid), appUser.toMap())
            ..set(fs.userStats.doc(user.uid), stats.toMap());
          await batch.commit();
          await user.updateDisplayName(appUser.displayName);
        } catch (e) {
          // Yarım kalmış hesabı geri al
          await user.delete().catchError((_) {});
          rethrow;
        }
      });

  @override
  Future<void> signIn(String email, String password) => guard(() async {
        await auth.signInWithEmailAndPassword(email: email.trim(), password: password);
      });

  @override
  Future<void> signOut() => guard(() => auth.signOut());

  @override
  Future<void> changePassword(String currentPassword, String newPassword) => guard(() async {
        final user = auth.currentUser;
        if (user == null || user.email == null) {
          throw const AppException('no-user', 'Oturum bulunamadı.');
        }
        await user.reauthenticateWithCredential(
          EmailAuthProvider.credential(email: user.email!, password: currentPassword),
        );
        await user.updatePassword(newPassword);
      });

  @override
  Future<void> sendPasswordReset(String email) =>
      guard(() => auth.sendPasswordResetEmail(email: email.trim()));
}

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(
    ref.watch(firebaseAuthProvider),
    ref.watch(firestoreServiceProvider),
  ),
);
