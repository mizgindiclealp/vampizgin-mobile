import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../repositories/card_repository.dart';
import '../repositories/game_repository.dart';
import 'auth_providers.dart';

/// Kart kataloğu – pasif kartlar da gelir: sahipleri albümde görmeye devam eder (T-AD-02).
/// Yeni oyunlarda yalnızca aktif kartlar verilir (narrator_repository).
final cardsProvider = StreamProvider<List<GameCard>>(
  (ref) => ref.watch(cardRepositoryProvider).watchCards(includeInactive: true),
);

final cardsByIdProvider = Provider<Map<String, GameCard>>((ref) {
  final cards = ref.watch(cardsProvider).value ?? const <GameCard>[];
  return {for (final c in cards) c.id: c};
});

final cardSetsProvider = StreamProvider<List<CardSet>>(
  (ref) => ref.watch(cardRepositoryProvider).watchSets(),
);

/// Oturumdaki kullanıcının albümü (kartId → UserCard)
final myCardsProvider = StreamProvider.autoDispose<Map<String, UserCard>>((ref) {
  final uid = ref.watch(currentUserProvider).value?.uid;
  if (uid == null) return Stream.value(const {});
  return ref
      .watch(cardRepositoryProvider)
      .watchMyCards(uid)
      .map((list) => {for (final c in list) c.cardId: c});
});

/// Anlatıcı: MVP oyları
final mvpVotesProvider = StreamProvider.autoDispose.family<List<MvpVote>, String>(
  (ref, gameId) => ref.watch(gameRepositoryProvider).watchMvpVotes(gameId),
);

/// Oyuncu: kendi MVP oyu
final myMvpVoteProvider = StreamProvider.autoDispose.family<MvpVote?, String>((ref, gameId) {
  final uid = ref.watch(currentUserProvider).value?.uid;
  if (uid == null) return Stream.value(null);
  return ref.watch(gameRepositoryProvider).watchMyMvpVote(gameId, uid);
});
