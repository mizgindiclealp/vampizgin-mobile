// Kısmen uygulandı: watchGameRoles (prompts/06). Kalanlar: prompts/08, 10
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  Stream<List<GameCard>> watchCards({bool includeInactive = false}) => throw UnimplementedError('FR-CARD-01');

  @override
  Stream<List<CardSet>> watchSets({bool includeInactive = false}) => throw UnimplementedError('FR-CARD-03');

  @override
  Stream<List<UserCard>> watchMyCards(String uid) => throw UnimplementedError('FR-CARD-01');

  @override
  Future<void> markSeen(String uid, String cardId) => throw UnimplementedError('FR-CARD-01');

  @override
  Future<void> saveCard(GameCard card) => throw UnimplementedError('FR-ADMIN-04');

  @override
  Future<void> setCardActive(String cardId, bool isActive) => throw UnimplementedError('FR-ADMIN-04');

  @override
  Future<void> saveSet(CardSet set) => throw UnimplementedError('FR-ADMIN-05');

  @override
  Stream<List<GameRole>> watchGameRoles({bool includeInactive = false}) =>
      fs.gameRoles.snapshots().map((q) => [
            for (final d in q.docs)
              if (includeInactive || (d.data()['isActive'] as bool? ?? true)) GameRole.fromDoc(d),
          ]);

  @override
  Future<void> saveGameRole(GameRole role) => throw UnimplementedError('FR-ADMIN-06');
}

final cardRepositoryProvider = Provider<CardRepository>(
  (ref) => FirestoreCardRepository(ref.watch(firestoreServiceProvider)),
);
