import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/card_providers.dart';
import '../../repositories/card_repository.dart';
import '../../repositories/user_repository.dart';
import '../../widgets/cards/game_card_view.dart';
import '../../widgets/state_views/error_view.dart';
import '../../widgets/state_views/loading_view.dart';

/// S17 – Kart Detay. FR-CARD-04, FR-CARD-05 – docs/modules/card-rewards.md §3
/// Karta dokununca döner: arkasında kartın hikâyesi (lore).
class CardDetailScreen extends ConsumerStatefulWidget {
  const CardDetailScreen({super.key, required this.cardId});

  final String cardId;

  @override
  ConsumerState<CardDetailScreen> createState() => _CardDetailScreenState();
}

class _CardDetailScreenState extends ConsumerState<CardDetailScreen> {
  bool _showLore = false;
  bool _markedSeen = false;

  @override
  Widget build(BuildContext context) {
    final cards = ref.watch(cardsByIdProvider);
    final sets = {for (final s in ref.watch(cardSetsProvider).value ?? const <CardSet>[]) s.id: s};
    final owned = (ref.watch(myCardsProvider).value ?? const <String, UserCard>{})[widget.cardId];
    final me = ref.watch(currentUserProvider).value;
    final theme = Theme.of(context);

    if (ref.watch(cardsProvider).isLoading && cards.isEmpty) return const Scaffold(body: LoadingView());
    final card = cards[widget.cardId];
    if (card == null) return Scaffold(appBar: AppBar(), body: const ErrorView(message: 'Kart bulunamadı.'));

    // Albümdeki "YENİ" rozetini kaldır
    if (owned != null && owned.isNew && !_markedSeen && me != null) {
      _markedSeen = true;
      ref.read(cardRepositoryProvider).markSeen(me.uid, card.id);
    }
    final isShowcase = me?.showcaseCardId == card.id;
    final width = MediaQuery.of(context).size.width > 600 ? 280.0 : 220.0;

    return Scaffold(
      appBar: AppBar(title: Text(owned == null ? 'Kilitli kart' : card.name)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: GestureDetector(
              onTap: owned == null ? null : () => setState(() => _showLore = !_showLore),
              child: owned == null
                  ? LockedCard(card: card, width: width)
                  : FlipCard(
                      showFront: !_showLore,
                      front: GameCardFace(card: card, width: width, count: owned.count),
                      back: _LoreSide(card: card, width: width),
                    ),
            ),
          ),
          if (owned != null)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('Hikâyesini okumak için karta dokun', textAlign: TextAlign.center),
            ),
          const SizedBox(height: 24),
          _Row(icon: Icons.diamond_outlined, label: 'Nadirlik', value: card.rarity.label, color: card.rarity.color),
          _Row(icon: Icons.collections_bookmark_outlined, label: 'Set', value: sets[card.setId]?.name ?? card.setId),
          _Row(icon: Icons.emoji_events_outlined, label: 'Nasıl kazanılır', value: CardArt.ruleText(card.awardRule)),
          if (owned != null) ...[
            _Row(icon: Icons.layers_outlined, label: 'Adet', value: '${owned.count}'),
            if (owned.firstEarnedAt case final d?)
              _Row(
                icon: Icons.event_outlined,
                label: 'İlk kazanma',
                value: '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}',
              ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: me == null
                  ? null
                  : () => ref.read(userRepositoryProvider).setShowcaseCard(me.uid, isShowcase ? null : card.id),
              icon: Icon(isShowcase ? Icons.star_rounded : Icons.star_outline_rounded),
              label: Text(isShowcase ? 'Vitrinden kaldır' : 'Profil vitrinime koy'),
            ),
          ] else
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text('Bu kartı henüz kazanmadın.', textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
            ),
        ],
      ),
    );
  }
}

class _LoreSide extends StatelessWidget {
  const _LoreSide({required this.card, required this.width});

  final GameCard card;
  final double width;

  @override
  Widget build(BuildContext context) {
    final c = card.rarity.color;
    return Container(
      width: width,
      height: width / 0.714,
      padding: EdgeInsets.all(width * 0.08),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(width * 0.08),
        color: const Color(0xFFEDE3CF),
        border: Border.all(color: c, width: 3),
      ),
      alignment: Alignment.center,
      child: Text(
        '“${card.lore}”',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: const Color(0xFF2A2118),
              fontStyle: FontStyle.italic,
              height: 1.4,
            ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.value, this.color});

  final IconData icon;
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon, color: color),
        title: Text(label, style: Theme.of(context).textTheme.labelMedium),
        subtitle: Text(value, style: Theme.of(context).textTheme.bodyLarge),
      );
}
