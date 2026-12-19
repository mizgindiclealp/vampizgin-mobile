// Uygulandı: prompts/04, 10
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_exception.dart';

import '../models/models.dart';
import '../services/firestore_service.dart';

/// Rol ve yetki matrisi (roles, permissions)
/// Gereksinimler ve davranış: docs/modules/ · Uygulama: docs/prompts/04-auth.md, 10-admin.md
abstract interface class RoleRepository {
  /// FR-ADMIN-03
  Stream<RoleDef?> watchRole(String roleId);

  /// FR-ADMIN-03
  Stream<List<RoleDef>> watchRoles();

  /// FR-ADMIN-03
  Future<List<PermissionDef>> getPermissions();

  /// FR-ADMIN-03
  Future<void> setRolePermissions(String roleId, List<String> permissions);

  /// FR-ADMIN-02
  Future<void> changeUserRole({required String actorId, required String targetUid, required SystemRole from, required SystemRole to});
}

class FirestoreRoleRepository implements RoleRepository {
  FirestoreRoleRepository(this.fs);

  final FirestoreService fs;

  @override
  Stream<RoleDef?> watchRole(String roleId) =>
      fs.roles.doc(roleId).snapshots().map((d) => d.exists ? RoleDef.fromDoc(d) : null);

  @override
  Stream<List<RoleDef>> watchRoles() => fs.roles.snapshots().map(
        (q) => q.docs.map(RoleDef.fromDoc).toList()..sort((a, b) => b.priority.compareTo(a.priority)),
      );

  @override
  Future<List<PermissionDef>> getPermissions() => guard(() async {
        final q = await fs.permissions.get();
        return q.docs.map(PermissionDef.fromDoc).toList()
          ..sort((a, b) => a.module == b.module ? a.key.compareTo(b.key) : a.module.compareTo(b.module));
      });

  @override
  Future<void> setRolePermissions(String roleId, List<String> permissions) => guard(() {
        // admin rolünün role.manage yetkisi kilitli – kendini kilitleme koruması
        if (roleId == 'admin' && !permissions.contains('role.manage')) {
          throw const AppException('locked', 'Admin rolünden role.manage yetkisi kaldırılamaz.');
        }
        return fs.roles.doc(roleId).update({'permissions': permissions});
      });

  @override
  Future<void> changeUserRole({required String actorId, required String targetUid, required SystemRole from, required SystemRole to}) =>
      guard(() {
        // Rol + denetim kaydı + bildirim: TEK batch (prompts/10 görev 3)
        final b = fs.batch();
        b.update(fs.users.doc(targetUid), {'role': to.value, 'updatedAt': FieldValue.serverTimestamp()});
        b.set(fs.moderationLogs.doc(), ModerationLog(
          id: '',
          actorId: actorId,
          targetUserId: targetUid,
          action: ModerationActionType.roleChange,
          reason: 'Rol değişikliği',
          oldValue: from.value,
          newValue: to.value,
        ).toMap());
        b.set(fs.notifications(targetUid).doc(), AppNotification(
          id: '',
          type: NotificationType.system,
          title: '🛡️ Rolün değişti',
          body: 'Yeni rolün: ${to.value}. Menüdeki bağlantıların güncellendi.',
        ).toMap());
        return b.commit();
      });
}

final roleRepositoryProvider = Provider<RoleRepository>(
  (ref) => FirestoreRoleRepository(ref.watch(firestoreServiceProvider)),
);
