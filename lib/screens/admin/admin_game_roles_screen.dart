import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/labels.dart';
import '../../models/models.dart';
import '../../providers/admin_providers.dart';
import '../../providers/auth_providers.dart';
import '../../repositories/card_repository.dart';
import '../../widgets/state_views/error_view.dart';
import '../../widgets/state_views/loading_view.dart';
import 'admin_common.dart';

const _baseRoles = {'vampire', 'villager'};

Color teamColor(Team t) => switch (t) {
      Team.village => const Color(0xFF4CAF50),
      Team.vampire => const Color(0xFFC62828),
      Team.neutral => const Color(0xFFE8B04B),
    };

/// "Köy Delisi" → "koy_delisi"
String slugify(String s) {
  const tr = {'ç': 'c', 'ğ': 'g', 'ı': 'i', 'ö': 'o', 'ş': 's', 'ü': 'u', 'â': 'a', 'î': 'i', 'û': 'u'};
  final lower = s.toLowerCase().split('').map((c) => tr[c] ?? c).join();
  return lower.replaceAll(RegExp('[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
}

/// S31 – Karakter Rolü Yönetimi. FR-ADMIN-06 – docs/modules/admin.md §3
class AdminGameRolesScreen extends ConsumerWidget {
  const AdminGameRolesScreen({super.key});

  void _open(BuildContext context, GameRole? role, List<GameRole> all) => Navigator.of(context).push(
        MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => _GameRoleForm(role: role, all: all)),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roles = ref.watch(allGameRolesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Karakter Rolleri')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _open(context, null, roles.value ?? const []),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Yeni rol'),
      ),
      body: roles.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(onRetry: () => ref.invalidate(allGameRolesProvider)),
        data: (list) {
          final sorted = [...list]..sort((a, b) => a.team.index == b.team.index ? a.name.compareTo(b.name) : a.team.index.compareTo(b.team.index));
          return ListView(
            padding: const EdgeInsets.only(bottom: 88),
            children: [
              const _ActionWarning(),
              for (final r in sorted)
                Opacity(
                  opacity: r.isActive ? 1 : 0.5,
                  child: ListTile(
                    leading: CircleAvatar(backgroundColor: teamColor(r.team).withValues(alpha: 0.3), child: Text(r.name.characters.first)),
                    title: Text(r.name),
                    subtitle: Text('${Labels.team(r.team)} · gece: ${Labels.nightAction(r.nightAction)} · min ${r.minPlayers} oyuncu'),
                    trailing: Switch(
                      value: r.isActive,
                      onChanged: _baseRoles.contains(r.key)
                          ? null // temel roller pasifleştirilemez
                          : (v) async {
                              if (!v &&
                                  !await confirmAction(context,
                                      title: '"${r.name}" pasifleştirilsin mi?',
                                      message: 'Yeni odalarda seçilemez. Devam eden oyunlar etkilenmez.',
                                      destructive: true)) {
                                return;
                              }
                              if (!context.mounted) return;
                              await runAdminAction(context, () => ref.read(cardRepositoryProvider).saveGameRole(r.copyWith(isActive: v)));
                            },
                    ),
                    onTap: () => _open(context, r, list),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ActionWarning extends StatelessWidget {
  const _ActionWarning();

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.all(16),
      color: c.tertiaryContainer.withValues(alpha: 0.4),
      child: const ListTile(
        leading: Icon(Icons.info_outline_rounded),
        title: Text('Yeni bir gece aksiyonu tipi eklemek uygulama güncellemesi gerektirir.'),
        subtitle: Text('Yeni roller mevcut aksiyonlardan (ısır, koru, sorgula…) birini kullanabilir.'),
      ),
    );
  }
}

class _GameRoleForm extends ConsumerStatefulWidget {
  const _GameRoleForm({required this.role, required this.all});

  final GameRole? role;
  final List<GameRole> all;

  @override
  ConsumerState<_GameRoleForm> createState() => _GameRoleFormState();
}

class _GameRoleFormState extends ConsumerState<_GameRoleForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.role?.name);
  late final _desc = TextEditingController(text: widget.role?.description);
  late final _uses = TextEditingController(text: widget.role?.actionUses?.toString() ?? '');
  late Team _team = widget.role?.team ?? Team.village;
  late Team _appears = widget.role?.appearsAsTeam ?? Team.village;
  late WinCondition _win = widget.role?.winCondition ?? WinCondition.team;
  late NightActionType? _action = widget.role?.nightAction;
  late String? _displayAs = widget.role?.displayAsRoleId;
  late int _weight = widget.role?.voteWeight ?? 1;
  late bool _public = widget.role?.isPublic ?? false;
  late double _minPlayers = (widget.role?.minPlayers ?? 5).clamp(5, 16).toDouble();
  bool _saving = false;

  bool get _isNew => widget.role == null;
  String get _key => widget.role?.key ?? slugify(_name.text);

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    _uses.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final uid = ref.read(currentUserProvider).value?.uid;
    final role = GameRole(
      key: _key,
      name: _name.text.trim(),
      team: _team,
      appearsAsTeam: _appears,
      winCondition: _win,
      nightAction: _action,
      actionUses: _action == null ? null : int.tryParse(_uses.text.trim()),
      displayAsRoleId: _displayAs,
      voteWeight: _weight,
      isPublic: _public,
      description: _desc.text.trim(),
      imageAsset: widget.role?.imageAsset ?? 'assets/roles/$_key.png',
      minPlayers: _minPlayers.round(),
      isActive: widget.role?.isActive ?? true,
      createdBy: widget.role?.createdBy ?? uid,
      createdAt: widget.role?.createdAt,
    );
    final ok = await confirmAction(context,
        title: _isNew ? 'Rol oluşturulsun mu?' : 'Değişiklikler kaydedilsin mi?',
        message: '${role.name} (${role.key}) · ${Labels.team(role.team)}',
        confirmLabel: 'Kaydet');
    if (!ok || !mounted) return;
    setState(() => _saving = true);
    final saved = await runAdminAction(context, () => ref.read(cardRepositoryProvider).saveGameRole(role), success: 'Rol kaydedildi');
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget label(String t) => Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 8),
          child: Text(t, style: theme.textTheme.titleSmall),
        );
    SegmentedButton<Team> teamPicker(Team value, ValueChanged<Team> onChanged) => SegmentedButton<Team>(
          segments: [for (final t in Team.values) ButtonSegment(value: t, label: Text(Labels.team(t)))],
          selected: {value},
          onSelectionChanged: (v) => setState(() => onChanged(v.first)),
        );

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? 'Yeni karakter rolü' : widget.role!.name),
        actions: [
          TextButton(onPressed: _saving ? null : _save, child: const Text('Kaydet')),
        ],
      ),
      body: Form(
        key: _form,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        onChanged: () => setState(() {}),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              maxLength: 30,
              decoration: InputDecoration(
                labelText: 'Rol adı *',
                helperText: 'Kimlik: ${_key.isEmpty ? '—' : _key}',
                border: const OutlineInputBorder(),
              ),
              validator: (v) {
                final t = (v ?? '').trim();
                if (t.length < 3) return 'En az 3 karakter';
                if (_isNew && widget.all.any((r) => r.key == slugify(t))) return 'Bu kimlikte bir rol zaten var';
                return null;
              },
            ),
            TextFormField(
              controller: _desc,
              maxLength: 300,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Açıklama *', border: OutlineInputBorder()),
              validator: (v) => (v ?? '').trim().length < 10 ? '10–300 karakter olmalı' : null,
            ),
            label('Takım'),
            teamPicker(_team, (t) => _team = t),
            label('Gözcü sorgusunda görünen takım'),
            teamPicker(_appears, (t) => _appears = t),
            label('Kazanma koşulu'),
            SegmentedButton<WinCondition>(
              segments: const [
                ButtonSegment(value: WinCondition.team, label: Text('Takımı kazanınca')),
                ButtonSegment(value: WinCondition.votedOut, label: Text('Oylanıp asılınca')),
              ],
              selected: {_win},
              onSelectionChanged: (v) => setState(() => _win = v.first),
            ),
            label('Gece aksiyonu'),
            DropdownButtonFormField<NightActionType?>(
              initialValue: _action,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: [
                for (final a in <NightActionType?>[null, ...NightActionType.values])
                  DropdownMenuItem(value: a, child: Text(Labels.nightAction(a))),
              ],
              onChanged: (v) => setState(() => _action = v),
            ),
            if (_action != null) ...[
              const SizedBox(height: 8),
              TextFormField(
                controller: _uses,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Kullanım hakkı',
                  helperText: 'Boş = her gece',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if ((v ?? '').trim().isEmpty) return null;
                  final n = int.tryParse(v!.trim());
                  return n == null || n < 1 || n > 10 ? '1–10 arası' : null;
                },
              ),
            ],
            label('Rol açıklanınca görünen rol (isteğe bağlı)'),
            DropdownButtonFormField<String?>(
              initialValue: _displayAs,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: [
                const DropdownMenuItem(value: null, child: Text('Kendisi')),
                for (final r in widget.all.where((r) => r.key != _key)) DropdownMenuItem(value: r.key, child: Text(r.name)),
              ],
              onChanged: (v) => setState(() => _displayAs = v),
            ),
            label('Oy ağırlığı'),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 1, label: Text('1')),
                ButtonSegment(value: 2, label: Text('2')),
                ButtonSegment(value: 3, label: Text('3')),
              ],
              selected: {_weight},
              onSelectionChanged: (v) => setState(() => _weight = v.first),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Herkese açık rol'),
              subtitle: const Text('Oyun başında herkes bu kişinin rolünü görür (ör. Haberci)'),
              value: _public,
              onChanged: (v) => setState(() => _public = v),
            ),
            label('En az oyuncu sayısı: ${_minPlayers.round()}'),
            Slider(
              value: _minPlayers,
              min: 5,
              max: 16,
              divisions: 11,
              label: '${_minPlayers.round()}',
              onChanged: (v) => setState(() => _minPlayers = v),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save_rounded),
              label: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );
  }
}
