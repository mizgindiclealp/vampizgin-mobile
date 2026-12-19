import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_routes.dart';
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/card_providers.dart';
import '../../providers/game_providers.dart';
import '../../widgets/cards/game_card_view.dart';
import '../../widgets/state_views/loading_view.dart';

/// S15 – Kart Ödülü (paket açma). FR-REWARD-05 – docs/05 §5
/// Her kapalı karta dokununca döner; nadirliğe göre parıltı artar, Efsanevi'de yıldızlar saçılır.
class RewardsScreen extends ConsumerStatefulWidget {
  const RewardsScreen({super.key, required this.gameId});

  final String gameId;

  @override
  ConsumerState<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends ConsumerState<RewardsScreen> {
  final _opened = <int>{};

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserProvider).value;
    final events = ref.watch(gameEventsProvider(widget.gameId)).value;
    final cardsById = ref.watch(cardsByIdProvider);
    final game = ref.watch(gameProvider(widget.gameId)).value;
    final theme = Theme.of(context);
    if (me == null || events == null || cardsById.isEmpty) return const Scaffold(body: LoadingView());

    final rewardEvent = events.where((e) => e.type == GameEventType.gameOver && e.data['rewards'] != null).lastOrNull;
    final mine = Map<String, dynamic>.from(
        (Map<String, dynamic>.from(rewardEvent?.data['rewards'] as Map? ?? const {}))[me.uid] as Map? ?? const {});
    final cards = [
      for (final id in (mine['cardIds'] as List?) ?? const []) ?cardsById[id],
    ];
    final allOpen = _opened.length == cards.length;
    final width = MediaQuery.of(context).size.width > 600 ? 180.0 : 140.0;

    return Scaffold(
      appBar: AppBar(title: const Text('Kartların')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            allOpen ? 'Hepsi senin! 🎉' : 'Kartlara dokun ve aç',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          Text('+${mine['xp'] ?? 0} XP', textAlign: TextAlign.center, style: TextStyle(color: theme.colorScheme.secondary)),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 16,
            children: [
              for (var i = 0; i < cards.length; i++)
                GestureDetector(
                  onTap: () => setState(() => _opened.add(i)),
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      FlipCard(
                        showFront: _opened.contains(i),
                        back: GameCardBack(width: width),
                        front: GameCardFace(card: cards[i], width: width),
                      ),
                      if (_opened.contains(i) && cards[i].rarity == Rarity.legendary) const _Sparkles(),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          if (!allOpen)
            TextButton(
              onPressed: () => setState(() => _opened.addAll(List.generate(cards.length, (i) => i))),
              child: const Text('Hepsini aç'),
            ),
          if (allOpen) ...[
            FilledButton.icon(
              onPressed: () => context.go(AppRoute.cards.path),
              icon: const Icon(Icons.collections_bookmark_rounded),
              label: const Text('Albüme Git'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => game == null ? context.go(AppRoute.home.path) : context.go('/room/${game.roomId}'),
              child: const Text('Lobiye Dön'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Efsanevi kart için yükselip sönen yıldızlar
class _Sparkles extends StatelessWidget {
  const _Sparkles();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 1400),
        builder: (context, t, _) => Opacity(
          opacity: (1 - t).clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, -60 * t),
            child: Transform.scale(
              scale: 0.8 + t,
              child: const Text('✨  🌟  ✨', style: TextStyle(fontSize: 32)),
            ),
          ),
        ),
      ),
    );
  }
}
