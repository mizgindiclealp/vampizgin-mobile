import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/labels.dart';
import '../../core/permissions/app_permission.dart';
import '../../core/router/app_routes.dart';
import '../../models/models.dart';
import '../../providers/admin_providers.dart';
import '../../providers/auth_providers.dart';
import '../../providers/card_providers.dart';
import '../../repositories/card_repository.dart';
import '../../widgets/cards/game_card_view.dart';
import '../../widgets/state_views/empty_view.dart';
import '../../widgets/state_views/error_view.dart';
import '../../widgets/state_views/loading_view.dart';
import 'admin_common.dart';

/// S29 – Kart Yönetimi (liste + Setler sekmesi). FR-ADMIN-04, FR-ADMIN-05 – docs/modules/admin.md §3
class AdminCardsScreen extends ConsumerWidget {
  const AdminCardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canSets = ref.watch(hasPermissionProvider(AppPermission.cardSetManage));
    final canCreate = ref.watch(hasPermissionProvider(AppPermission.cardCreate));
    return DefaultTabController(
      length: canSets ? 2 : 1,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kart Yönetimi'),
          bottom: canSets ? const TabBar(tabs: [Tab(text: 'Kartlar'), Tab(text: 'Setler')]) : null,
        ),
        floatingActionButton: canCreate
            ? FloatingActionButton.extended(
                onPressed: () => context.push(AppRoute.adminCardEdit.path),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Yeni kart'),
              )
            : null,
        body: canSets ? const TabBarView(children: [_CardsTab(), _SetsTab()]) : const _CardsTab(),
      ),
    );
  }
}

class _CardsTab extends ConsumerStatefulWidget {
  const _CardsTab();

  @override
  ConsumerState<_CardsTab> createState() => _CardsTabState();
}

class _CardsTabState extends ConsumerState<_CardsTab> {
  String _q = '';
  String? _setId;
  Rarity? _rarity;
  bool _showInactive = true;

  @override
  Widget build(BuildContext context) {
    final cards = ref.watch(cardsProvider);
    final sets = ref.watch(allSetsProvider).value ?? const <CardSet>[];
    final canEdit = ref.watch(hasPermissionProvider(AppPermission.cardUpdate)) ||
        ref.watch(hasPermissionProvider(AppPermission.cardDelete));
    final setNames = {for (final s in sets) s.id: s.name};

    Future<void> setActive(GameCard c, bool v) async {
      if (!v) {
        final ok = await confirmAction(
          context,
          title: '"${c.name}" pasifleştirilsin mi?',
          message: 'Kart yeni oyunlarda verilmez. Kazanmış oyuncuların albümünde kalır. İstediğin zaman tekrar açabilirsin.',
          confirmLabel: 'Pasifleştir',
          destructive: true,
        );
        if (!ok) return;
      }
      if (!context.mounted) return;
      await runAdminAction(context, () => ref.read(cardRepositoryProvider).setCardActive(c.id, v));
    }

    return cards.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorView(onRetry: () => ref.invalidate(cardsProvider)),
      data: (all) {
        final list = all
            .where((c) => _showInactive || c.isActive)
            .where((c) => _setId == null || c.setId == _setId)
            .where((c) => _rarity == null || c.rarity == _rarity)
            .where((c) => _q.isEmpty || c.name.toLowerCase().contains(_q))
            .toList()
          ..sort((a, b) => a.rarity.index == b.rarity.index ? a.name.compareTo(b.name) : a.rarity.index.compareTo(b.rarity.index));
        return ListView(
          padding: const EdgeInsets.only(bottom: 88),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        hintText: 'Kart ara',
                        prefixIcon: Icon(Icons.search_rounded),
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
                    ),
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<String?>(
                    value: _setId,
                    hint: const Text('Tüm setler'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Tüm setler')),
                      for (final s in sets) DropdownMenuItem(value: s.id, child: Text(s.name)),
                    ],
                    onChanged: (v) => setState(() => _setId = v),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final r in Rarity.values)
                    Padding(
                      padding: const EdgeInsets.all(4),
                      child: FilterChip(
                        label: Text(r.label),
                        selected: _rarity == r,
                        selectedColor: r.color.withValues(alpha: 0.35),
                        onSelected: (v) => setState(() => _rarity = v ? r : null),
                      ),
                    ),
                ],
              ),
            ),
            SwitchListTile(
              dense: true,
              title: const Text('Pasif kartları göster'),
              value: _showInactive,
              onChanged: (v) => setState(() => _showInactive = v),
            ),
            if (list.isEmpty)
              const EmptyView(icon: Icons.style_outlined, title: 'Eşleşen kart yok')
            else
              for (final c in list)
                Opacity(
                  opacity: c.isActive ? 1 : 0.5,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: c.rarity.color.withValues(alpha: 0.3),
                      child: Text(CardArt.forCard(c), style: const TextStyle(fontSize: 20)),
                    ),
                    title: Text(c.name),
                    subtitle: Text('${setNames[c.setId] ?? c.setId} · ${Labels.awardRule(c.awardRule)}'
                        '${c.awardRule == AwardRule.luckyDrop && c.dropChance != null ? ' %${(c.dropChance! * 100).toStringAsFixed(1)}' : ''}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TagChip(c.rarity.label, color: c.rarity.color),
                        Switch(value: c.isActive, onChanged: canEdit ? (v) => setActive(c, v) : null),
                      ],
                    ),
                    onTap: canEdit ? () => context.push('${AppRoute.adminCardEdit.path}?cardId=${c.id}') : null,
                  ),
                ),
          ],
        );
      },
    );
  }
}

class _SetsTab extends ConsumerWidget {
  const _SetsTab();

  Future<void> _edit(BuildContext context, WidgetRef ref, CardSet? set) async {
    final result = await showDialog<(String, String)>(context: context, builder: (_) => _SetDialog(set: set));
    if (result == null || !context.mounted) return;
    final uid = ref.read(currentUserProvider).value?.uid;
    final (name, desc) = result;
    await runAdminAction(
      context,
      () => ref.read(cardRepositoryProvider).saveSet(set == null
          ? CardSet(id: '', name: name, description: desc, coverAsset: 'assets/cards/set_default.png', createdBy: uid)
          : set.copyWith(name: name, description: desc)),
      success: 'Set kaydedildi',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sets = ref.watch(allSetsProvider);
    final cards = ref.watch(cardsProvider).value ?? const <GameCard>[];
    return sets.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorView(onRetry: () => ref.invalidate(allSetsProvider)),
      data: (list) => ListView(
        padding: const EdgeInsets.only(bottom: 88),
        children: [
          ListTile(
            leading: const Icon(Icons.add_box_outlined),
            title: const Text('Yeni set'),
            onTap: () => _edit(context, ref, null),
          ),
          const Divider(height: 1),
          for (final s in list)
            ListTile(
              leading: const Icon(Icons.collections_bookmark_outlined),
              title: Text(s.name),
              subtitle: Text('${cards.where((c) => c.setId == s.id && c.isActive).length} aktif kart · ${s.description}',
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              trailing: Switch(
                value: s.isActive,
                onChanged: (v) async {
                  if (!v &&
                      !await confirmAction(context,
                          title: 'Set pasifleştirilsin mi?',
                          message: 'Set albümde ve set tamamlama başarımında görünmez olur.',
                          destructive: true)) {
                    return;
                  }
                  if (!context.mounted) return;
                  await runAdminAction(context, () => ref.read(cardRepositoryProvider).saveSet(s.copyWith(isActive: v)));
                },
              ),
              onTap: () => _edit(context, ref, s),
            ),
        ],
      ),
    );
  }
}

class _SetDialog extends StatefulWidget {
  const _SetDialog({this.set});

  final CardSet? set;

  @override
  State<_SetDialog> createState() => _SetDialogState();
}

class _SetDialogState extends State<_SetDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.set?.name);
  late final _desc = TextEditingController(text: widget.set?.description);

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.set == null ? 'Yeni set' : 'Seti düzenle'),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Set adı'),
              validator: (v) => (v ?? '').trim().length < 3 ? 'En az 3 karakter' : null,
            ),
            TextFormField(
              controller: _desc,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Açıklama'),
              validator: (v) => (v ?? '').trim().length < 10 ? 'En az 10 karakter' : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Vazgeç')),
        FilledButton(
          onPressed: () {
            if (_form.currentState!.validate()) Navigator.pop(context, (_name.text.trim(), _desc.text.trim()));
          },
          child: const Text('Kaydet'),
        ),
      ],
    );
  }
}
