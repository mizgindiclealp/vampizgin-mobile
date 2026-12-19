import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_routes.dart';
import '../../models/models.dart';
import '../../providers/card_providers.dart';
import '../../widgets/cards/game_card_view.dart';
import '../../widgets/state_views/empty_view.dart';
import '../../widgets/state_views/error_view.dart';
import '../../widgets/state_views/loading_view.dart';
import '../shell/main_shell.dart';

/// S16 – Kart Albümü. FR-CARD-01 … FR-CARD-03 – docs/05 §5
class AlbumScreen extends ConsumerStatefulWidget {
  const AlbumScreen({super.key});

  @override
  ConsumerState<AlbumScreen> createState() => _AlbumScreenState();
}

class _AlbumScreenState extends ConsumerState<AlbumScreen> {
  Rarity? _rarity;
  bool _ownedOnly = false;
  String? _setId;

  @override
  Widget build(BuildContext context) {
    final cardsAsync = ref.watch(cardsProvider);
    final sets = ref.watch(cardSetsProvider).value ?? const <CardSet>[];
    final mine = ref.watch(myCardsProvider).value ?? const <String, UserCard>{};
    final theme = Theme.of(context);
    final setId = _setId ?? sets.firstOrNull?.id;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Menü',
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => shellScaffoldKey.currentState?.openDrawer(),
        ),
        title: const Text('Kart Albümü'),
      ),
      body: cardsAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(onRetry: () => ref.invalidate(cardsProvider)),
        data: (all) {
          final inSet = all
              .where((c) => c.isActive || mine.containsKey(c.id))
              .where((c) => setId == null || c.setId == setId)
              .toList()
            ..sort((a, b) => a.rarity.index.compareTo(b.rarity.index));
          final ownedInSet = inSet.where((c) => mine.containsKey(c.id)).length;
          final shown = inSet
              .where((c) => _rarity == null || c.rarity == _rarity)
              .where((c) => !_ownedOnly || mine.containsKey(c.id))
              .toList();

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                sliver: SliverList.list(
                  children: [
                    if (sets.length > 1)
                      SegmentedButton<String>(
                        segments: [for (final s in sets) ButtonSegment(value: s.id, label: Text(s.name))],
                        selected: {setId ?? ''},
                        onSelectionChanged: (v) => setState(() => _setId = v.first),
                      )
                    else if (sets.isNotEmpty)
                      Text(sets.first.name, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: inSet.isEmpty ? 0 : ownedInSet / inSet.length,
                              minHeight: 10,
                              color: theme.colorScheme.secondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text('$ownedInSet / ${inSet.length}', style: theme.textTheme.titleMedium),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        ChoiceChip(
                          label: const Text('Tümü'),
                          selected: _rarity == null,
                          onSelected: (_) => setState(() => _rarity = null),
                        ),
                        for (final r in Rarity.values)
                          ChoiceChip(
                            label: Text(r.label),
                            selected: _rarity == r,
                            avatar: CircleAvatar(backgroundColor: r.color, radius: 6),
                            onSelected: (_) => setState(() => _rarity = r),
                          ),
                      ],
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Sadece sahip olduklarım'),
                      value: _ownedOnly,
                      onChanged: (v) => setState(() => _ownedOnly = v),
                    ),
                  ],
                ),
              ),
              if (shown.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyView(
                    icon: Icons.style_outlined,
                    title: mine.isEmpty ? 'Henüz kartın yok' : 'Bu filtrede kart yok',
                    message: mine.isEmpty ? 'İlk oyununu oyna, ilk kartını kazan! 🃏' : null,
                    actionLabel: mine.isEmpty ? 'Oda Kur' : null,
                    onAction: mine.isEmpty ? () => context.push(AppRoute.roomCreate.path) : null,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverLayoutBuilder(
                    builder: (context, c) {
                      final cols = c.crossAxisExtent > 600 ? 5 : 3; // telefon 3, tablet 5
                      return SliverGrid.count(
                        crossAxisCount: cols,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.714,
                        children: [
                          for (final card in shown)
                            LayoutBuilder(
                              builder: (context, box) {
                                final owned = mine[card.id];
                                return GestureDetector(
                                  onTap: () => context.push('/cards/${card.id}'),
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      owned != null
                                          ? GameCardFace(card: card, width: box.maxWidth, count: owned.count)
                                          : LockedCard(card: card, width: box.maxWidth),
                                      if (owned?.isNew ?? false)
                                        Positioned(
                                          top: -6,
                                          right: -6,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: theme.colorScheme.primary,
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: const Text('YENİ', style: TextStyle(fontSize: 10)),
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                        ],
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
