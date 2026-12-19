// İSKELET – metot gövdeleri ilgili prompt'ta yazılacak.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../services/firestore_service.dart';

/// Oyun akışı (games ve alt koleksiyonları)
/// Gereksinimler ve davranış: docs/modules/ · Uygulama: docs/prompts/06, 07, 08
abstract interface class GameRepository {
  /// FR-ROOM-08
  Future<String> startGame({required Room room, required List<RoomMember> members, required List<GameRole> gameRoles});

  /// FR-GAME-05
  Stream<Game?> watchGame(String gameId);

  /// FR-GAME-08
  Stream<List<GamePlayer>> watchPlayers(String gameId);

  /// FR-GAME-01
  Stream<GameSecret?> watchSecret(String gameId, String uid);

  /// FR-GAME-04
  Stream<List<GameSecret>> watchAllSecrets(String gameId);

  /// FR-GAME-13
  Stream<List<GameEvent>> watchEvents(String gameId);

  /// FR-GAME-10
  Stream<List<ChatMessage>> watchMessages(String gameId, ChatChannel channel);

  /// FR-GAME-04
  Stream<List<NightAction>> watchNightActions(String gameId, int dayNumber);

  /// FR-GAME-07
  Stream<List<Vote>> watchVotes(String gameId, int dayNumber);

  /// FR-GAME-01
  Future<void> markRoleSeen(String gameId, String uid);

  /// FR-GAME-03
  Future<void> submitNightAction(String gameId, NightAction action);

  /// FR-GAME-07
  Future<void> submitVote(String gameId, Vote vote);

  /// FR-REWARD-02
  Future<void> submitMvpVote(String gameId, MvpVote vote);

  /// FR-GAME-10
  Future<void> sendMessage(String gameId, ChatMessage message);

  /// FR-REWARD-04
  Future<void> distributeRewards(String gameId);
}

class FirestoreGameRepository implements GameRepository {
  FirestoreGameRepository(this.fs);

  final FirestoreService fs;

  @override
  Future<String> startGame({required Room room, required List<RoomMember> members, required List<GameRole> gameRoles}) => throw UnimplementedError('FR-ROOM-08');

  @override
  Stream<Game?> watchGame(String gameId) => throw UnimplementedError('FR-GAME-05');

  @override
  Stream<List<GamePlayer>> watchPlayers(String gameId) => throw UnimplementedError('FR-GAME-08');

  @override
  Stream<GameSecret?> watchSecret(String gameId, String uid) => throw UnimplementedError('FR-GAME-01');

  @override
  Stream<List<GameSecret>> watchAllSecrets(String gameId) => throw UnimplementedError('FR-GAME-04');

  @override
  Stream<List<GameEvent>> watchEvents(String gameId) => throw UnimplementedError('FR-GAME-13');

  @override
  Stream<List<ChatMessage>> watchMessages(String gameId, ChatChannel channel) => throw UnimplementedError('FR-GAME-10');

  @override
  Stream<List<NightAction>> watchNightActions(String gameId, int dayNumber) => throw UnimplementedError('FR-GAME-04');

  @override
  Stream<List<Vote>> watchVotes(String gameId, int dayNumber) => throw UnimplementedError('FR-GAME-07');

  @override
  Future<void> markRoleSeen(String gameId, String uid) => throw UnimplementedError('FR-GAME-01');

  @override
  Future<void> submitNightAction(String gameId, NightAction action) => throw UnimplementedError('FR-GAME-03');

  @override
  Future<void> submitVote(String gameId, Vote vote) => throw UnimplementedError('FR-GAME-07');

  @override
  Future<void> submitMvpVote(String gameId, MvpVote vote) => throw UnimplementedError('FR-REWARD-02');

  @override
  Future<void> sendMessage(String gameId, ChatMessage message) => throw UnimplementedError('FR-GAME-10');

  @override
  Future<void> distributeRewards(String gameId) => throw UnimplementedError('FR-REWARD-04');
}

final gameRepositoryProvider = Provider<GameRepository>(
  (ref) => FirestoreGameRepository(ref.watch(firestoreServiceProvider)),
);
