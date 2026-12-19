// İSKELET – metot gövdeleri ilgili prompt'ta yazılacak.
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  Stream<RoleDef?> watchRole(String roleId) => throw UnimplementedError('FR-ADMIN-03');

  @override
  Stream<List<RoleDef>> watchRoles() => throw UnimplementedError('FR-ADMIN-03');

  @override
  Future<List<PermissionDef>> getPermissions() => throw UnimplementedError('FR-ADMIN-03');

  @override
  Future<void> setRolePermissions(String roleId, List<String> permissions) => throw UnimplementedError('FR-ADMIN-03');

  @override
  Future<void> changeUserRole({required String actorId, required String targetUid, required SystemRole from, required SystemRole to}) => throw UnimplementedError('FR-ADMIN-02');
}

final roleRepositoryProvider = Provider<RoleRepository>(
  (ref) => FirestoreRoleRepository(ref.watch(firestoreServiceProvider)),
);
