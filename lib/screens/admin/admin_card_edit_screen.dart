import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/labels.dart';
import '../../models/models.dart';
import '../../providers/admin_providers.dart';
import '../../providers/auth_providers.dart';
import '../../providers/card_providers.dart';
import '../../repositories/card_repository.dart';
import '../../widgets/cards/game_card_view.dart';
import '../../widgets/state_views/loading_view.dart';
import 'admin_common.dart';

/// S30 – Kart Oluştur / Düzenle. FR-ADMIN-04 – docs/modules/admin.md §3 (form validasyonları)
/// [cardId] null → yeni kart.
class AdminCardEditScreen extends ConsumerWidget {
  const AdminCardEditScreen({super.key, this.cardId});

  final String? cardId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (cardId == null) return const _CardForm(card: null);
    final cards = ref.watch(cardsProvider);
    final card = cards.value?.where((c) => c.id == cardId).firstOrNull;
    if (card == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kartı düzenle')),
        body: cards.isLoading ? const LoadingView() : const Center(child: Text('Kart bulunamadı.')),
      );
    }
    return _CardForm(card: card);
  }
}

class _CardForm extends ConsumerStatefulWidget {
  const _CardForm({required this.card});

  final GameCard? card;

  @override
  ConsumerState<_CardForm> createState() => _CardFormState();
}

class _CardFormState extends ConsumerState<_CardForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.card?.name);
  late final _lore = TextEditingController(text: widget.card?.lore);
  late final _drop = TextEditingController(
    text: widget.card?.dropChance == null ? '' : (widget.card!.dropChance! * 100).toStringAsFixed(1),
  );
  late String? _setId = widget.card?.setId;
  late Rarity _rarity = widget.card?.rarity ?? Rarity.common;
  late AwardRule _rule = widget.card?.awardRule ?? AwardRule.participation;
  late String _asset = widget.card?.imageAsset ?? CardArt.assetPaths.first;
  late String? _roleId = widget.card?.relatedGameRoleId;
  bool _saving = false;

  bool get _isNew => widget.card == null;

  @override
  void dispose() {
    _name.dispose();
    _lore.dispose();
    _drop.dispose();
    super.dispose();
  }

  GameCard _build(String uid) {
    return GameCard(
      id: widget.card?.id ?? '',
      name: _name.text.trim().isEmpty ? 'Kart adı' : _name.text.trim(),
      lore: _lore.text.trim(),
      setId: _setId ?? '',
      rarity: _rarity,
      awardRule: _rule,
      dropChance: _rule == AwardRule.luckyDrop ? (double.tryParse(_drop.text.replaceAll(',', '.')) ?? 0) / 100 : null,
      imageAsset: _asset,
      relatedGameRoleId: _roleId,
      isActive: widget.card?.isActive ?? true,
      createdBy: widget.card?.createdBy ?? uid,
      createdAt: widget.card?.createdAt,
    );
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final uid = ref.read(currentUserProvider).value?.uid ?? '';
    final card = _build(uid);
    final ok = await confirmAction(
      context,
      title: _isNew ? 'Kart oluşturulsun mu?' : 'Değişiklikler kaydedilsin mi?',
      message: '${card.name} · ${card.rarity.label} · ${Labels.awardRule(card.awardRule)}',
      confirmLabel: 'Kaydet',
    );
    if (!ok || !mounted) return;
    setState(() => _saving = true);
    final saved = await runAdminAction(context, () => ref.read(cardRepositoryProvider).saveCard(card),
        success: _isNew ? 'Kart oluşturuldu – albümde silüet olarak görünür' : 'Kart güncellendi');
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final sets = (ref.watch(allSetsProvider).value ?? const <CardSet>[]).where((s) => s.isActive || s.id == _setId).toList();
    final roles = ref.watch(allGameRolesProvider).value ?? const <GameRole>[];
    _setId ??= sets.firstOrNull?.id;
    final preview = _build('');

    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? 'Yeni kart' : 'Kartı düzenle')),
      body: Form(
        key: _form,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        onChanged: () => setState(() {}),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(child: GameCardFace(card: preview, width: 170)),
            const SizedBox(height: 8),
            Center(child: Text('Canlı önizleme', style: Theme.of(context).textTheme.bodySmall)),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              maxLength: 40,
              decoration: const InputDecoration(labelText: 'Kart adı *', border: OutlineInputBorder()),
              validator: (v) {
                final t = (v ?? '').trim();
                if (t.isEmpty) return 'Kart adı zorunlu';
                if (t.length < 3) return 'En az 3 karakter';
                return null;
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _lore,
              maxLength: 300,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Hikâye (lore) *', border: OutlineInputBorder()),
              validator: (v) => (v ?? '').trim().length < 10 ? '10–300 karakter olmalı' : null,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              key: ValueKey('set-${sets.length}'),
              initialValue: _setId,
              decoration: const InputDecoration(labelText: 'Set *', border: OutlineInputBorder()),
              items: [for (final s in sets) DropdownMenuItem(value: s.id, child: Text(s.name))],
              validator: (v) => v == null ? 'Bir set seç' : null,
              onChanged: (v) => setState(() => _setId = v),
            ),
            const SizedBox(height: 16),
            Text('Nadirlik', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<Rarity>(
              segments: [for (final r in Rarity.values) ButtonSegment(value: r, label: Text(r.label, style: const TextStyle(fontSize: 12)))],
              selected: {_rarity},
              onSelectionChanged: (v) => setState(() => _rarity = v.first),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<AwardRule>(
              initialValue: _rule,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Kazanma kuralı *', border: OutlineInputBorder()),
              items: [for (final r in AwardRule.values) DropdownMenuItem(value: r, child: Text(Labels.awardRule(r)))],
              onChanged: (v) => setState(() => _rule = v ?? _rule),
            ),
            if (_rule == AwardRule.luckyDrop) ...[
              const SizedBox(height: 8),
              TextFormField(
                controller: _drop,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Düşme şansı (%) *',
                  helperText: '0,1 ile 20 arası (Kanlı Ay: 3)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final d = double.tryParse((v ?? '').replaceAll(',', '.'));
                  if (d == null || d < 0.1 || d > 20) return '0,1 – 20 arasında bir sayı gir';
                  return null;
                },
              ),
            ],
            const SizedBox(height: 16),
            Text('Görsel', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in CardArt.assetPaths)
                  ChoiceChip(
                    label: Text(CardArt.forAsset(a), style: const TextStyle(fontSize: 22)),
                    selected: _asset == a,
                    onSelected: (_) => setState(() => _asset = a),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String?>(
              initialValue: _roleId,
              decoration: const InputDecoration(labelText: 'İlgili karakter rolü (isteğe bağlı)', border: OutlineInputBorder()),
              items: [
                const DropdownMenuItem(value: null, child: Text('Yok')),
                for (final r in roles) DropdownMenuItem(value: r.key, child: Text(r.name)),
              ],
              onChanged: (v) => setState(() => _roleId = v),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.save_rounded),
              label: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );
  }
}
