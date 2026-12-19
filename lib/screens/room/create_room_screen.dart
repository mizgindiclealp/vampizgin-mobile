import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/app_exception.dart';
import '../../game_engine/role_distributor.dart';
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/room_providers.dart';
import '../../repositories/room_repository.dart';
import '../../widgets/state_views/error_view.dart';
import '../../widgets/state_views/loading_view.dart';

/// S06 – Oda Kur. FR-ROOM-01, FR-ROOM-03 – docs/modules/room-lobby.md §3
class CreateRoomScreen extends ConsumerStatefulWidget {
  const CreateRoomScreen({super.key});

  @override
  ConsumerState<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends ConsumerState<CreateRoomScreen> {
  int _maxPlayers = 10;
  Set<String> _roles = {'doctor', 'seer'};
  int _night = 60;
  int _day = 180;
  int _vote = 60;
  bool _revealOnDeath = false;
  bool _vampireChat = true;
  bool _isPublic = true;
  bool _loading = false;

  /// docs/07-game-rules §2 öneri tablosu
  Set<String> _recommended(int n) {
    if (n <= 7) return {'doctor', 'seer'};
    if (n <= 11) return {'doctor', 'seer', 'hunter', 'drunk', 'herald', 'jester'};
    return {'doctor', 'seer', 'hunter', 'drunk', 'gravedigger', 'mukhtar', 'herald', 'jester', 'vampire_lord'};
  }

  Future<void> _create() async {
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;
    setState(() => _loading = true);
    try {
      final room = await ref.read(roomRepositoryProvider).createRoom(
            narrator: user,
            isPublic: _isPublic,
            settings: RoomSettings(
              maxPlayers: _maxPlayers,
              enabledRoleIds: _roles.toList()..sort(),
              nightSeconds: _night,
              daySeconds: _day,
              voteSeconds: _vote,
              revealRoleOnDeath: _revealOnDeath,
              vampireChat: _vampireChat,
            ),
          );
      if (mounted) context.pushReplacement('/room/${room.id}');
    } on AppException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rolesAsync = ref.watch(gameRolesProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Oda Kur')),
      body: rolesAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(onRetry: () => ref.invalidate(gameRolesProvider)),
        data: (allRoles) {
          final specials = allRoles
              .where((r) => r.key != 'vampire' && r.key != 'villager')
              .toList()
            ..sort((a, b) => a.minPlayers.compareTo(b.minPlayers));
          final vampires = RoleDistributor.vampireCount(_maxPlayers);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Anlatıcı sensin', style: theme.textTheme.titleMedium),
              Text(
                'Oynamayacaksın; rolleri görür, geceyi ve oylamayı sen yönetirsin.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              Text('En fazla oyuncu: $_maxPlayers', style: theme.textTheme.titleSmall),
              Slider(
                value: _maxPlayers.toDouble(),
                min: RoleDistributor.minPlayers.toDouble(),
                max: RoleDistributor.maxPlayers.toDouble(),
                divisions: RoleDistributor.maxPlayers - RoleDistributor.minPlayers,
                label: '$_maxPlayers',
                onChanged: (v) => setState(() => _maxPlayers = v.round()),
              ),
              Text('Bu sayıda $vampires vampir olur.', style: theme.textTheme.bodySmall),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(child: Text('Özel roller', style: theme.textTheme.titleSmall)),
                  TextButton.icon(
                    onPressed: () => setState(() => _roles = _recommended(_maxPlayers)),
                    icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                    label: const Text('Önerilen'),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final r in specials)
                    FilterChip(
                      label: Text('${r.name}${r.minPlayers > 5 ? ' (${r.minPlayers}+)' : ''}'),
                      selected: _roles.contains(r.key),
                      onSelected: (on) => setState(() => on ? _roles.add(r.key) : _roles.remove(r.key)),
                      tooltip: r.description,
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Oyuncu sayısı rolün alt sınırından azsa o rol oyuna girmez. Kalan oyuncular Köylü olur.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              Text('Süreler', style: theme.textTheme.titleSmall),
              _SecondsTile(label: 'Gece', value: _night, options: const [30, 60, 90], onChanged: (v) => setState(() => _night = v)),
              _SecondsTile(label: 'Gündüz tartışma', value: _day, options: const [60, 120, 180, 300], onChanged: (v) => setState(() => _day = v)),
              _SecondsTile(label: 'Oylama', value: _vote, options: const [30, 60, 90], onChanged: (v) => setState(() => _vote = v)),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Ölen oyuncunun rolü açıklansın'),
                value: _revealOnDeath,
                onChanged: (v) => setState(() => _revealOnDeath = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Vampir fısıltısı (gece gizli sohbet)'),
                value: _vampireChat,
                onChanged: (v) => setState(() => _vampireChat = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Herkese açık oda'),
                subtitle: const Text('Ana sayfadaki "Açık Odalar" listesinde görünür'),
                value: _isPublic,
                onChanged: (v) => setState(() => _isPublic = v),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _loading ? null : _create,
                icon: _loading
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.add_home_rounded),
                label: const Text('Odayı Kur'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SecondsTile extends StatelessWidget {
  const _SecondsTile({required this.label, required this.value, required this.options, required this.onChanged});

  final String label;
  final int value;
  final List<int> options;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      trailing: DropdownButton<int>(
        value: value,
        items: [for (final o in options) DropdownMenuItem(value: o, child: Text('$o sn'))],
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }
}
