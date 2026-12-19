// Uygulandı: prompts/06 (startGame), prompts/07 (izleme, hamleler). Kalan: distributeRewards, submitMvpVote → prompts/08
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_exception.dart';
import '../game_engine/game_engine.dart' as eng;
import 'engine_mappers.dart';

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

  /// Oyuncunun bu geceki kendi aksiyonu (kurallar gereği yalnız kendi dokümanını okuyabilir)
  Stream<NightAction?> watchMyNightAction(String gameId, int dayNumber, String uid);

  /// Oyuncunun bu turdaki kendi oyu
  Stream<Vote?> watchMyVote(String gameId, int dayNumber, String uid);

  /// FR-GAME-03
  Future<void> submitNightAction(String gameId, NightAction action);

  /// FR-GAME-07
  Future<void> submitVote(String gameId, Vote vote);

  /// FR-REWARD-02
  Future<void> submitMvpVote(String gameId, MvpVote vote);

  /// Anlatıcı: tüm MVP oyları
  Stream<List<MvpVote>> watchMvpVotes(String gameId);

  /// Oyuncunun kendi MVP oyu
  Stream<MvpVote?> watchMyMvpVote(String gameId, String uid);

  /// FR-GAME-10
  Future<void> sendMessage(String gameId, ChatMessage message);

  /// FR-REWARD-04
  Future<void> distributeRewards(String gameId);
}

class FirestoreGameRepository implements GameRepository {
  FirestoreGameRepository(this.fs);

  final FirestoreService fs;

  /// Oyunu başlatır – docs/modules/room-lobby.md §4 madde 6. TEK batch:
  /// games/{id} + her oyuncu için players & secrets + events(game_started) + rooms(in_game)
  @override
  Future<String> startGame({
    required Room room,
    required List<RoomMember> members,
    required List<GameRole> gameRoles,
  }) =>
      guard(() async {
        final defs = toRoleDefs(gameRoles.where((r) => r.isActive));
        final ids = [for (final m in members) m.uid];
        final error = eng.RoleDistributor.validate(ids.length, room.settings.enabledRoleIds, defs);
        if (error != null) throw AppException('failed-precondition', error);

        final assignments = const eng.RoleDistributor().distribute(
          playerIds: ids,
          enabledRoleKeys: room.settings.enabledRoleIds,
          roles: defs,
          rng: Random.secure(),
        );
        final roleCounts = <String, int>{};
        for (final a in assignments.values) {
          roleCounts[a.roleKey] = (roleCounts[a.roleKey] ?? 0) + 1;
        }

        final gameRef = fs.games.doc();
        final game = Game(
          id: gameRef.id,
          roomId: room.id,
          narratorId: room.narratorId,
          status: GameStatus.active,
          phase: GamePhase.roleReveal,
          settings: room.settings,
          playerIds: ids,
          aliveIds: ids,
          roleCounts: roleCounts,
        );

        final b = fs.batch()..set(gameRef, game.toMap());
        for (final m in members) {
          final a = assignments[m.uid]!;
          b.set(
            fs.gamePlayers(gameRef.id).doc(m.uid),
            GamePlayer(uid: m.uid, displayName: m.displayName, avatarId: m.avatarId).toMap(),
          );
          b.set(
            fs.gameSecrets(gameRef.id).doc(m.uid),
            GameSecret(
              uid: m.uid,
              gameRoleId: a.roleKey,
              displayRoleId: a.displayRoleKey,
              team: toTeam(a.side),
              allies: a.allies,
              actionUsesLeft: a.actionUsesLeft,
            ).toMap(),
          );
        }
        b.set(
          fs.gameEvents(gameRef.id).doc(),
          GameEvent(
            id: '',
            dayNumber: 1,
            phase: GamePhase.roleReveal,
            type: GameEventType.gameStarted,
            text: 'Gece düştü. Köyde ${ids.length} kişi var ve aralarında vampirler dolaşıyor…',
          ).toMap(),
        );
        b.update(fs.rooms.doc(room.id), {
          'status': RoomStatus.inGame.value,
          'currentGameId': gameRef.id,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        await b.commit();
        return gameRef.id;
      });

  @override
  Stream<Game?> watchGame(String gameId) =>
      fs.games.doc(gameId).snapshots().map((d) => d.exists ? Game.fromDoc(d) : null);

  @override
  Stream<List<GamePlayer>> watchPlayers(String gameId) => fs
      .gamePlayers(gameId)
      .snapshots()
      .map((q) => q.docs.map(GamePlayer.fromDoc).toList());

  @override
  Stream<GameSecret?> watchSecret(String gameId, String uid) => fs
      .gameSecrets(gameId)
      .doc(uid)
      .snapshots()
      .map((d) => d.exists ? GameSecret.fromDoc(d) : null);

  @override
  Stream<List<GameSecret>> watchAllSecrets(String gameId) => fs
      .gameSecrets(gameId)
      .snapshots()
      .map((q) => q.docs.map(GameSecret.fromDoc).toList());

  @override
  Stream<List<GameEvent>> watchEvents(String gameId) => fs
      .gameEvents(gameId)
      .orderBy('createdAt')
      .snapshots()
      .map((q) => q.docs.map(GameEvent.fromDoc).toList());

  @override
  Stream<List<ChatMessage>> watchMessages(String gameId, ChatChannel channel) => fs
      .chatMessages(gameId)
      .where('channel', isEqualTo: channel.value)
      .snapshots()
      // Sıralama istemcide: bileşik indeks gerektirmez; sunucu saati henüz yazılmamış
      // (yeni gönderilmiş) mesaj en sona düşer. Bir oyundaki mesaj sayısı küçüktür.
      .map((q) {
        final list = q.docs.map(ChatMessage.fromDoc).toList()
          ..sort((a, b) => (a.createdAt ?? DateTime(2100)).compareTo(b.createdAt ?? DateTime(2100)));
        return list.length > 200 ? list.sublist(list.length - 200) : list;
      });

  @override
  Stream<List<NightAction>> watchNightActions(String gameId, int dayNumber) => fs
      .nightActions(gameId)
      .where('dayNumber', isEqualTo: dayNumber)
      .snapshots()
      .map((q) => q.docs.map(NightAction.fromDoc).toList());

  @override
  Stream<NightAction?> watchMyNightAction(String gameId, int dayNumber, String uid) => fs
      .nightActions(gameId)
      .doc('${dayNumber}_$uid')
      .snapshots()
      .map((d) => d.exists ? NightAction.fromDoc(d) : null)
      .handleError((_) {}); // henüz yoksa kurallar okumayı reddedebilir

  @override
  Stream<List<Vote>> watchVotes(String gameId, int dayNumber) => fs
      .votes(gameId)
      .where('dayNumber', isEqualTo: dayNumber)
      .snapshots()
      .map((q) => q.docs.map(Vote.fromDoc).toList());

  @override
  Stream<Vote?> watchMyVote(String gameId, int dayNumber, String uid) => fs
      .votes(gameId)
      .doc('${dayNumber}_$uid')
      .snapshots()
      .map((d) => d.exists ? Vote.fromDoc(d) : null)
      .handleError((_) {});

  @override
  Future<void> markRoleSeen(String gameId, String uid) =>
      guard(() => fs.gamePlayers(gameId).doc(uid).update({'hasSeenRole': true}));

  @override
  Future<void> submitNightAction(String gameId, NightAction action) => guard(
        () => fs.nightActions(gameId).doc('${action.dayNumber}_${action.actorId}').set(action.toMap()),
      );

  @override
  Future<void> submitVote(String gameId, Vote vote) =>
      guard(() => fs.votes(gameId).doc('${vote.dayNumber}_${vote.voterId}').set(vote.toMap()));

  @override
  Future<void> submitMvpVote(String gameId, MvpVote vote) =>
      guard(() => fs.mvpVotes(gameId).doc(vote.voterId).set(vote.toMap()));

  @override
  Stream<List<MvpVote>> watchMvpVotes(String gameId) =>
      fs.mvpVotes(gameId).snapshots().map((q) => q.docs.map(MvpVote.fromDoc).toList());

  @override
  Stream<MvpVote?> watchMyMvpVote(String gameId, String uid) => fs
      .mvpVotes(gameId)
      .doc(uid)
      .snapshots()
      .map((d) => d.exists ? MvpVote.fromDoc(d) : null)
      .handleError((_) {});

  @override
  Future<void> sendMessage(String gameId, ChatMessage message) =>
      guard(() => fs.chatMessages(gameId).add(message.toMap()));

  @override
  Future<void> distributeRewards(String gameId) =>
      throw UnsupportedError('Ödüller anlatıcı tarafından NarratorRepository.distributeRewards ile dağıtılır.');
}

final gameRepositoryProvider = Provider<GameRepository>(
  (ref) => FirestoreGameRepository(ref.watch(firestoreServiceProvider)),
);
