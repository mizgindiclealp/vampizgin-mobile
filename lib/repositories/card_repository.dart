// Uygulandı: prompts/06, 08, 10
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_exception.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';

/// Kartlar, setler ve kullanıcı albümü
/// Gereksinimler ve davranış: docs/modules/ · Uygulama: docs/prompts/08-card-rewards.md, 10-admin.md
abstract interface class CardRepository {
  /// FR-CARD-01
  Stream<List<GameCard>> watchCards({bool includeInactive = false});

  /// FR-CARD-03
  Stream<List<CardSet>> watchSets({bool includeInactive = false});

  /// FR-CARD-01
  Stream<List<UserCard>> watchMyCards(String uid);

  /// FR-CARD-01
  Future<void> markSeen(String uid, String cardId);

  /// FR-ADMIN-04
  Future<void> saveCard(GameCard card);

  /// FR-ADMIN-04
  Future<void> setCardActive(String cardId, bool isActive);

  /// FR-ADMIN-05
  Future<void> saveSet(CardSet set);

  /// FR-ADMIN-06
  Stream<List<GameRole>> watchGameRoles({bool includeInactive = false});

  /// FR-ADMIN-06
  Future<void> saveGameRole(GameRole role);
}

class FirestoreCardRepository implements CardRepository {
  FirestoreCardRepository(this.fs);

  final FirestoreService fs;

  @override
  Stream<List<GameCard>> watchCards({bool includeInactive = false}) => fs.cards.snapshots().map((q) => [
        for (final d in q.docs)
          if (includeInactive || (d.data()['isActive'] as bool? ?? true)) GameCard.fromDoc(d),
      ]);

  @override
  Stream<List<CardSet>> watchSets({bool includeInactive = false}) => fs.cardSets.snapshots().map((q) => [
        for (final d in q.docs)
          if (includeInactive || (d.data()['isActive'] as bool? ?? true)) CardSet.fromDoc(d),
      ]);

  @override
  Stream<List<UserCard>> watchMyCards(String uid) =>
      fs.userCards(uid).snapshots().map((q) => q.docs.map(UserCard.fromDoc).toList());

  @override
  Future<void> markSeen(String uid, String cardId) =>
      guard(() => fs.userCards(uid).doc(cardId).update({'isNew': false}));

  @override
  Future<void> saveCard(GameCard card) => guard(() {
        // Boş kimlik = yeni kart (otomatik kimlik). Düzenlemede yalnızca form alanları değişir.
        final ref = card.id.isEmpty ? fs.cards.doc() : fs.cards.doc(card.id);
        final data = card.toMap()..['updatedAt'] = FieldValue.serverTimestamp();
        if (card.id.isNotEmpty) data.remove('createdAt');
        return ref.set(data, SetOptions(merge: true));
      });

  @override
  Future<void> setCardActive(String cardId, bool isActive) => guard(() => fs.cards.doc(cardId).update({
        'isActive': isActive,
        'updatedAt': FieldValue.serverTimestamp(),
      }));

  @override
  Future<void> saveSet(CardSet set) => guard(() {
        final ref = set.id.isEmpty ? fs.cardSets.doc() : fs.cardSets.doc(set.id);
        final data = set.toMap()..['updatedAt'] = FieldValue.serverTimestamp();
        if (set.id.isNotEmpty) data.remove('createdAt');
        return ref.set(data, SetOptions(merge: true));
      });

  @override
  Stream<List<GameRole>> watchGameRoles({bool includeInactive = false}) =>
      fs.gameRoles.snapshots().map((q) => [
            for (final d in q.docs)
              if (includeInactive || (d.data()['isActive'] as bool? ?? true)) GameRole.fromDoc(d),
          ]);

  @override
  Future<void> saveGameRole(GameRole role) => guard(() async {
        // Temel roller (vampire, villager) pasifleştirilemez – modules/admin.md §3 S31
        if (!role.isActive && const {'vampire', 'villager'}.contains(role.key)) {
          throw const AppException('base-role', 'Vampir ve Köylü rolleri pasifleştirilemez.');
        }
        final ref = fs.gameRoles.doc(role.key);
        final data = role.toMap()..['updatedAt'] = FieldValue.serverTimestamp();
        if ((await ref.get()).exists) data.remove('createdAt');
        await ref.set(data, SetOptions(merge: true));
      });
}

final cardRepositoryProvider = Provider<CardRepository>(
  (ref) => FirestoreCardRepository(ref.watch(firestoreServiceProvider)),
);
