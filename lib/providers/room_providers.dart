import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../repositories/card_repository.dart';
import '../repositories/room_repository.dart';
import '../repositories/stats_repository.dart';
import 'auth_providers.dart';

/// Lobi: oda dokümanı (FR-ROOM-05)
final roomProvider = StreamProvider.autoDispose.family<Room?, String>(
  (ref, roomId) => ref.watch(roomRepositoryProvider).watchRoom(roomId),
);

/// Lobi: üyeler (FR-ROOM-05)
final roomMembersProvider = StreamProvider.autoDispose.family<List<RoomMember>, String>(
  (ref, roomId) => ref.watch(roomRepositoryProvider).watchMembers(roomId),
);

/// Ana sayfa: herkese açık odalar
final publicRoomsProvider = StreamProvider.autoDispose<List<Room>>(
  (ref) => ref.watch(roomRepositoryProvider).watchPublicRooms(),
);

/// Ana sayfa: anlatıcısı olduğum açık odalar ("Lobiye dön")
final myNarratedRoomsProvider = StreamProvider.autoDispose<List<Room>>((ref) {
  final uid = ref.watch(currentUserProvider).value?.uid;
  if (uid == null) return Stream.value(const []);
  return ref.watch(roomRepositoryProvider).watchMyNarratedRooms(uid);
});

/// Aktif karakter rolleri (oda ayarları ve oyun başlatma)
final gameRolesProvider = StreamProvider<List<GameRole>>(
  (ref) => ref.watch(cardRepositoryProvider).watchGameRoles(),
);

/// Oturumdaki kullanıcının istatistikleri (seviye, unvan, XP)
final myStatsProvider = StreamProvider.autoDispose<UserStats?>((ref) {
  final uid = ref.watch(currentUserProvider).value?.uid;
  if (uid == null) return Stream.value(null);
  return ref.watch(statsRepositoryProvider).watchStats(uid);
});
