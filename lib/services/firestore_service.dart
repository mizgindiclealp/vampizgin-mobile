import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/collections.dart';

/// Firestore koleksiyon referansları için tek giriş noktası.
/// Koleksiyon yolları yalnızca burada kurulur (docs/03 §4 madde 4).
class FirestoreService {
  FirestoreService(this.db);

  final FirebaseFirestore db;

  FsCol col(String path) => db.collection(path);

  // ── Kök koleksiyonlar ──
  FsCol get users => col(Collections.users);
  FsCol get roles => col(Collections.roles);
  FsCol get permissions => col(Collections.permissions);
  FsCol get gameRoles => col(Collections.gameRoles);
  FsCol get rooms => col(Collections.rooms);
  FsCol get games => col(Collections.games);
  FsCol get cardSets => col(Collections.cardSets);
  FsCol get cards => col(Collections.cards);
  FsCol get achievements => col(Collections.achievements);
  FsCol get userStats => col(Collections.userStats);
  FsCol get seasons => col(Collections.seasons);
  FsCol get friendships => col(Collections.friendships);
  FsCol get reports => col(Collections.reports);
  FsCol get moderationLogs => col(Collections.moderationLogs);

  // ── Alt koleksiyonlar ──
  FsCol roomMembers(String roomId) =>
      rooms.doc(roomId).collection(SubCollections.roomMembers);
  FsCol gamePlayers(String gameId) =>
      games.doc(gameId).collection(SubCollections.gamePlayers);
  FsCol gameSecrets(String gameId) =>
      games.doc(gameId).collection(SubCollections.gameSecrets);
  FsCol nightActions(String gameId) =>
      games.doc(gameId).collection(SubCollections.nightActions);
  FsCol votes(String gameId) => games.doc(gameId).collection(SubCollections.votes);
  FsCol gameEvents(String gameId) =>
      games.doc(gameId).collection(SubCollections.gameEvents);
  FsCol chatMessages(String gameId) =>
      games.doc(gameId).collection(SubCollections.chatMessages);
  FsCol mvpVotes(String gameId) =>
      games.doc(gameId).collection(SubCollections.mvpVotes);
  FsCol userCards(String uid) => users.doc(uid).collection(SubCollections.userCards);
  FsCol userAchievements(String uid) =>
      users.doc(uid).collection(SubCollections.userAchievements);
  FsCol notifications(String uid) =>
      users.doc(uid).collection(SubCollections.notifications);

  WriteBatch batch() => db.batch();
}

typedef FsCol = CollectionReference<Map<String, dynamic>>;

final firestoreProvider = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

final firestoreServiceProvider =
    Provider<FirestoreService>((ref) => FirestoreService(ref.watch(firestoreProvider)));
