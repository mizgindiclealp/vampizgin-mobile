import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_exception.dart';
import '../core/utils/room_code.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';

/// Oda ve lobi (rooms, members) – docs/modules/room-lobby.md
abstract interface class RoomRepository {
  /// FR-ROOM-01, FR-ROOM-02
  Future<Room> createRoom({required AppUser narrator, required RoomSettings settings, required bool isPublic});

  /// FR-ROOM-04
  Future<Room?> findOpenRoomByCode(String code);

  /// FR-ROOM-04 (oda açık ve dolu değilse)
  Future<void> joinRoom(Room room, AppUser user);

  /// FR-ROOM-04
  Future<void> leaveRoom(String roomId, String uid);

  /// FR-ROOM-06
  Future<void> setReady(String roomId, String uid, bool isReady);

  /// FR-ROOM-07 (anlatıcı)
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

  /// Kullanıcının anlatıcısı olduğu açık/oyundaki odalar ("Lobiye dön" için).
  Stream<List<Room>> watchMyNarratedRooms(String uid);

  /// GELİŞTİRME: Admin anlatıcı lobiye test botu ekler (kimlik `bot_` ile başlar).
  Future<void> addBot(String roomId, int index);
}

class FirestoreRoomRepository implements RoomRepository {
  FirestoreRoomRepository(this.fs);

  final FirestoreService fs;

  static const botNames = [
    'Bot Ayşe', 'Bot Mehmet', 'Bot Zeynep', 'Bot Ali', 'Bot Elif', 'Bot Can',
    'Bot Derya', 'Bot Emre', 'Bot Selin', 'Bot Kerem', 'Bot Nil', 'Bot Ozan',
    'Bot Pelin', 'Bot Umut', 'Bot Yaren', 'Bot Baran',
  ];

  @override
  Future<Room> createRoom({
    required AppUser narrator,
    required RoomSettings settings,
    required bool isPublic,
  }) =>
      guard(() async {
        // Benzersiz kod: açık odalar arasında çakışırsa yeniden üret (FR-ROOM-02)
        var code = RoomCode.generate();
        for (var i = 0; i < 5 && await findOpenRoomByCode(code) != null; i++) {
          code = RoomCode.generate();
        }
        final ref = fs.rooms.doc();
        final room = Room(
          id: ref.id,
          code: code,
          narratorId: narrator.uid,
          narratorName: narrator.displayName,
          status: RoomStatus.open,
          isPublic: isPublic,
          settings: settings,
        );
        await ref.set(room.toMap());
        return room;
      });

  @override
  Future<Room?> findOpenRoomByCode(String code) => guard(() async {
        final q = await fs.rooms
            .where('code', isEqualTo: RoomCode.normalize(code))
            .where('status', isEqualTo: RoomStatus.open.value)
            .limit(1)
            .get();
        return q.docs.isEmpty ? null : Room.fromDoc(q.docs.first);
      });

  @override
  Future<void> joinRoom(Room room, AppUser user) => guard(() async {
        final roomRef = fs.rooms.doc(room.id);
        final memberRef = fs.roomMembers(room.id).doc(user.uid);
        await fs.db.runTransaction((tx) async {
          final snap = await tx.get(roomRef);
          if (!snap.exists) throw const AppException('not-found', 'Oda bulunamadı.');
          final current = Room.fromDoc(snap);
          if (current.narratorId == user.uid) return; // anlatıcı üye olmaz
          final existing = await tx.get(memberRef);
          if (existing.exists) return; // zaten üye
          if (current.status != RoomStatus.open) {
            throw const AppException('failed-precondition', 'Bu odada oyun başlamış veya oda kapanmış.');
          }
          if (current.memberCount >= current.settings.maxPlayers) {
            throw const AppException('failed-precondition', 'Oda dolu.');
          }
          tx.set(
            memberRef,
            RoomMember(uid: user.uid, displayName: user.displayName, avatarId: user.avatarId).toMap(),
          );
          tx.update(roomRef, {
            'memberCount': FieldValue.increment(1),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        });
      });

  /// Üyeyi siler ve sayacı azaltır (ayrılma ve atma için ortak).
  Future<void> _removeMember(String roomId, String uid) => guard(() async {
        final roomRef = fs.rooms.doc(roomId);
        final memberRef = fs.roomMembers(roomId).doc(uid);
        await fs.db.runTransaction((tx) async {
          final m = await tx.get(memberRef);
          if (!m.exists) return;
          tx.delete(memberRef);
          tx.update(roomRef, {
            'memberCount': FieldValue.increment(-1),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        });
      });

  @override
  Future<void> leaveRoom(String roomId, String uid) => _removeMember(roomId, uid);

  @override
  Future<void> kickMember(String roomId, String uid) => _removeMember(roomId, uid);

  @override
  Future<void> setReady(String roomId, String uid, bool isReady) =>
      guard(() => fs.roomMembers(roomId).doc(uid).update({'isReady': isReady}));

  @override
  Future<void> updateSettings(String roomId, RoomSettings settings) => guard(
        () => fs.rooms.doc(roomId).update({
          'settings': settings.toMap(),
          'updatedAt': FieldValue.serverTimestamp(),
        }),
      );

  @override
  Future<void> closeRoom(String roomId) => guard(
        () => fs.rooms.doc(roomId).update({
          'status': RoomStatus.closed.value,
          'updatedAt': FieldValue.serverTimestamp(),
        }),
      );

  @override
  Stream<Room?> watchRoom(String roomId) =>
      fs.rooms.doc(roomId).snapshots().map((d) => d.exists ? Room.fromDoc(d) : null);

  @override
  Stream<List<RoomMember>> watchMembers(String roomId) => fs
      .roomMembers(roomId)
      .orderBy('joinedAt')
      .snapshots()
      .map((q) => q.docs.map(RoomMember.fromDoc).toList());

  @override
  Stream<List<Room>> watchPublicRooms({int limit = 20}) => fs.rooms
      .where('isPublic', isEqualTo: true)
      .where('status', isEqualTo: RoomStatus.open.value)
      .orderBy('createdAt', descending: true)
      .limit(limit)
      .snapshots()
      .map((q) => q.docs.map(Room.fromDoc).toList());

  @override
  Stream<List<Room>> watchMyNarratedRooms(String uid) => fs.rooms
      .where('narratorId', isEqualTo: uid)
      .where('status', whereIn: [RoomStatus.open.value, RoomStatus.inGame.value])
      .snapshots()
      .map((q) => q.docs.map(Room.fromDoc).toList());

  @override
  Future<void> addBot(String roomId, int index) => guard(() async {
        final id = 'bot_${index + 1}';
        final batch = fs.batch()
          ..set(
            fs.roomMembers(roomId).doc(id),
            RoomMember(
              uid: id,
              displayName: botNames[index % botNames.length],
              avatarId: 'avatar_${index % 8 + 1}',
              isReady: true,
            ).toMap(),
          )
          ..update(fs.rooms.doc(roomId), {
            'memberCount': FieldValue.increment(1),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        await batch.commit();
      });
}

final roomRepositoryProvider = Provider<RoomRepository>(
  (ref) => FirestoreRoomRepository(ref.watch(firestoreServiceProvider)),
);
