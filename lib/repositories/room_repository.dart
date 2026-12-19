// İSKELET – metot gövdeleri ilgili prompt'ta yazılacak.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../services/firestore_service.dart';

/// Oda ve lobi (rooms, members)
/// Gereksinimler ve davranış: docs/modules/ · Uygulama: docs/prompts/06-room-lobby.md
abstract interface class RoomRepository {
  /// FR-ROOM-01
  Future<Room> createRoom({required AppUser narrator, required RoomSettings settings, required bool isPublic});

  /// FR-ROOM-04
  Future<Room?> findOpenRoomByCode(String code);

  /// FR-ROOM-04
  Future<void> joinRoom(Room room, AppUser user);

  /// FR-ROOM-04
  Future<void> leaveRoom(String roomId, String uid);

  /// FR-ROOM-06
  Future<void> setReady(String roomId, String uid, bool isReady);

  /// FR-ROOM-07
  Future<void> kickMember(String roomId, String uid);

  /// FR-ROOM-03
  Future<void> updateSettings(String roomId, RoomSettings settings);

  /// FR-ROOM-01
  Future<void> closeRoom(String roomId);

  /// FR-ROOM-05
  Stream<Room?> watchRoom(String roomId);

  /// FR-ROOM-05
  Stream<List<RoomMember>> watchMembers(String roomId);

  /// FR-ROOM-04
  Stream<List<Room>> watchPublicRooms({int limit = 20});
}

class FirestoreRoomRepository implements RoomRepository {
  FirestoreRoomRepository(this.fs);

  final FirestoreService fs;

  @override
  Future<Room> createRoom({required AppUser narrator, required RoomSettings settings, required bool isPublic}) => throw UnimplementedError('FR-ROOM-01');

  @override
  Future<Room?> findOpenRoomByCode(String code) => throw UnimplementedError('FR-ROOM-04');

  @override
  Future<void> joinRoom(Room room, AppUser user) => throw UnimplementedError('FR-ROOM-04');

  @override
  Future<void> leaveRoom(String roomId, String uid) => throw UnimplementedError('FR-ROOM-04');

  @override
  Future<void> setReady(String roomId, String uid, bool isReady) => throw UnimplementedError('FR-ROOM-06');

  @override
  Future<void> kickMember(String roomId, String uid) => throw UnimplementedError('FR-ROOM-07');

  @override
  Future<void> updateSettings(String roomId, RoomSettings settings) => throw UnimplementedError('FR-ROOM-03');

  @override
  Future<void> closeRoom(String roomId) => throw UnimplementedError('FR-ROOM-01');

  @override
  Stream<Room?> watchRoom(String roomId) => throw UnimplementedError('FR-ROOM-05');

  @override
  Stream<List<RoomMember>> watchMembers(String roomId) => throw UnimplementedError('FR-ROOM-05');

  @override
  Stream<List<Room>> watchPublicRooms({int limit = 20}) => throw UnimplementedError('FR-ROOM-04');
}

final roomRepositoryProvider = Provider<RoomRepository>(
  (ref) => FirestoreRoomRepository(ref.watch(firestoreServiceProvider)),
);
