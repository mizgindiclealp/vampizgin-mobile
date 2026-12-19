import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/permissions/app_permission.dart';
import '../core/utils/user_status.dart';
import '../models/models.dart';
import '../repositories/auth_repository.dart';
import '../repositories/role_repository.dart';
import '../repositories/user_repository.dart';

/// Firebase Auth oturumu – FR-AUTH-05
final authStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);

/// Oturum açmış kullanıcının `users/{uid}` dokümanı (yoksa null).
final currentUserProvider = StreamProvider<AppUser?>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchUser(uid);
});

/// Kullanıcının yetkileri – docs/06 §3.
/// Backend kurallarıyla aynı mantık: admin her şeye yetkili, askıdaki kullanıcı hiçbir şeye.
final currentPermissionsProvider = StreamProvider<Set<AppPermission>>((ref) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null || user.isSuspendedNow) {
    return Stream.value(const <AppPermission>{});
  }
  if (user.role == SystemRole.admin) {
    return Stream.value(AppPermission.values.toSet());
  }
  return ref.watch(roleRepositoryProvider).watchRole(user.role.value).map(
        (role) => {
          for (final key in role?.permissions ?? const <String>[])
            ?AppPermission.fromKey(key),
        },
      );
});

/// Kısayol: `ref.watch(hasPermissionProvider(AppPermission.cardCreate))`
final hasPermissionProvider = Provider.family<bool, AppPermission>(
  (ref, permission) =>
      ref.watch(currentPermissionsProvider).value?.contains(permission) ?? false,
);
