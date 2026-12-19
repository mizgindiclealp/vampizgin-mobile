import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../repositories/game_repository.dart';
import '../repositories/narrator_repository.dart';
import 'auth_providers.dart';
import 'room_providers.dart';

final gameProvider = StreamProvider.autoDispose.family<Game?, String>(
  (ref, id) => ref.watch(gameRepositoryProvider).watchGame(id),
);

final gamePlayersProvider = StreamProvider.autoDispose.family<List<GamePlayer>, String>(
  (ref, id) => ref.watch(gameRepositoryProvider).watchPlayers(id),
);

final gameEventsProvider = StreamProvider.autoDispose.family<List<GameEvent>, String>(
  (ref, id) => ref.watch(gameRepositoryProvider).watchEvents(id),
);

/// Oyuncunun kendi gizli rolü
final mySecretProvider = StreamProvider.autoDispose.family<GameSecret?, String>((ref, id) {
  final uid = ref.watch(currentUserProvider).value?.uid;
  if (uid == null) return Stream.value(null);
  return ref.watch(gameRepositoryProvider).watchSecret(id, uid);
});

/// Anlatıcı: tüm gizli roller
final allSecretsProvider = StreamProvider.autoDispose.family<List<GameSecret>, String>(
  (ref, id) => ref.watch(gameRepositoryProvider).watchAllSecrets(id),
);

typedef GameDay = ({String gameId, int day});

/// Anlatıcı: bu gecenin aksiyonları
final nightActionsProvider = StreamProvider.autoDispose.family<List<NightAction>, GameDay>(
  (ref, k) => ref.watch(gameRepositoryProvider).watchNightActions(k.gameId, k.day),
);

/// Anlatıcı: bu turun oyları
final votesProvider = StreamProvider.autoDispose.family<List<Vote>, GameDay>(
  (ref, k) => ref.watch(gameRepositoryProvider).watchVotes(k.gameId, k.day),
);

final myNightActionProvider = StreamProvider.autoDispose.family<NightAction?, GameDay>((ref, k) {
  final uid = ref.watch(currentUserProvider).value?.uid;
  if (uid == null) return Stream.value(null);
  return ref.watch(gameRepositoryProvider).watchMyNightAction(k.gameId, k.day, uid);
});

final myVoteProvider = StreamProvider.autoDispose.family<Vote?, GameDay>((ref, k) {
  final uid = ref.watch(currentUserProvider).value?.uid;
  if (uid == null) return Stream.value(null);
  return ref.watch(gameRepositoryProvider).watchMyVote(k.gameId, k.day, uid);
});

typedef GameChannel = ({String gameId, ChatChannel channel});

final chatProvider = StreamProvider.autoDispose.family<List<ChatMessage>, GameChannel>(
  (ref, k) => ref.watch(gameRepositoryProvider).watchMessages(k.gameId, k.channel),
);

/// Karakter rolleri anahtara göre (ad, açıklama, aksiyon)
final gameRolesByKeyProvider = Provider<Map<String, GameRole>>((ref) {
  final roles = ref.watch(gameRolesProvider).value ?? const <GameRole>[];
  return {for (final r in roles) r.key: r};
});

/// Anlatıcı için birleşik anlık görüntü (hepsi yüklendiğinde dolu)
final gameSnapshotProvider = Provider.autoDispose.family<GameSnapshot?, String>((ref, id) {
  final game = ref.watch(gameProvider(id)).value;
  final players = ref.watch(gamePlayersProvider(id)).value;
  final secrets = ref.watch(allSecretsProvider(id)).value;
  final events = ref.watch(gameEventsProvider(id)).value;
  final roles = ref.watch(gameRolesByKeyProvider);
  if (game == null || players == null || secrets == null || events == null || roles.isEmpty) return null;
  return GameSnapshot(game: game, players: players, secrets: secrets, roles: roles, events: events);
});
