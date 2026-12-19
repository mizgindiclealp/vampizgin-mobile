import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/router/app_routes.dart';
import '../../game_engine/role_distributor.dart';
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/room_providers.dart';
import '../../repositories/engine_mappers.dart';
import '../../repositories/game_repository.dart';
import '../../repositories/room_repository.dart';
import '../../widgets/common/avatar_circle.dart';
import '../../widgets/state_views/error_view.dart';
import '../../widgets/state_views/loading_view.dart';

/// S08 – Lobi. FR-ROOM-05 … FR-ROOM-09 – docs/modules/room-lobby.md, docs/05 §5
class LobbyScreen extends ConsumerStatefulWidget {
  const LobbyScreen({super.key, required this.roomId});

  final String roomId;

  @override
  ConsumerState<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends ConsumerState<LobbyScreen> {
  bool _busy = false;
  bool _navigated = false;

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on AppException catch (e) {
      if (mounted) _snack(e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _confirm(String title, String body, String ok) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Vazgeç')),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(ok)),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserProvider).value;
    final roomAsync = ref.watch(roomProvider(widget.roomId));
    final membersAsync = ref.watch(roomMembersProvider(widget.roomId));

    // Oyun başlayınca / oda kapanınca / atılınca yönlendir (FR-ROOM-05, FR-ROOM-07)
    ref.listen(roomProvider(widget.roomId), (prev, next) {
      final room = next.value;
      if (room == null || _navigated || me == null) return;
      if (room.status == RoomStatus.inGame && room.currentGameId != null) {
        _navigated = true;
        final isNarrator = room.narratorId == me.uid;
        context.pushReplacement(
          isNarrator ? '/game/${room.currentGameId}/narrator' : '/game/${room.currentGameId}/role',
        );
      } else if (room.status == RoomStatus.closed && room.narratorId != me.uid) {
        _navigated = true;
        _snack('Anlatıcı odayı kapattı.');
        context.go(AppRoute.home.path);
      }
    });
    ref.listen(roomMembersProvider(widget.roomId), (prev, next) {
      final wasIn = prev?.value?.any((m) => m.uid == me?.uid) ?? false;
      final isIn = next.value?.any((m) => m.uid == me?.uid) ?? false;
      if (wasIn && !isIn && !_navigated) {
        _navigated = true;
        context.go(AppRoute.home.path);
      }
    });

    return roomAsync.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (e, _) => Scaffold(appBar: AppBar(), body: ErrorView(onRetry: () => ref.invalidate(roomProvider(widget.roomId)))),
      data: (room) {
        if (room == null || me == null) {
          return Scaffold(appBar: AppBar(), body: const ErrorView(message: 'Oda bulunamadı.'));
        }
        final members = membersAsync.value ?? const <RoomMember>[];
        final isNarrator = room.narratorId == me.uid;
        return Scaffold(
          appBar: AppBar(title: const Text('Lobi')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (room.status == RoomStatus.inGame && room.currentGameId != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: FilledButton.icon(
                    onPressed: () => context.pushReplacement(isNarrator
                        ? '/game/${room.currentGameId}/narrator'
                        : '/game/${room.currentGameId}/role'),
                    icon: const Icon(Icons.nightlight_round),
                    label: const Text('Oyun sürüyor – oyuna dön'),
                  ),
                ),
              _CodeCard(code: room.code),
              const SizedBox(height: 12),
              _SettingsSummary(room: room),
              const SizedBox(height: 16),
              Text('Oyuncular (${members.length}/${room.settings.maxPlayers})',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.auto_stories_rounded)),
                  title: Text(room.narratorName),
                  subtitle: const Text('Anlatıcı · oynamaz'),
                ),
              ),
              if (membersAsync.isLoading && members.isEmpty)
                const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
              if (!membersAsync.isLoading && members.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Henüz kimse katılmadı. Kodu arkadaşlarınla paylaş!', textAlign: TextAlign.center),
                ),
              for (final m in members)
                Card(
                  child: ListTile(
                    leading: AvatarCircle(avatarId: m.avatarId, size: 40),
                    title: Text(m.displayName + (m.uid == me.uid ? ' (sen)' : '')),
                    subtitle: Text(m.isReady ? 'Hazır ✅' : 'Bekliyor…'),
                    trailing: isNarrator
                        ? IconButton(
                            tooltip: 'Odadan çıkar',
                            icon: const Icon(Icons.person_remove_outlined),
                            onPressed: _busy
                                ? null
                                : () async {
                                    if (await _confirm('Oyuncuyu çıkar', '${m.displayName} odadan çıkarılsın mı?', 'Çıkar')) {
                                      await _run(() => ref.read(roomRepositoryProvider).kickMember(room.id, m.uid));
                                    }
                                  },
                          )
                        : null,
                  ),
                ),
              const SizedBox(height: 16),
              if (isNarrator) _narratorControls(room, members, me) else _playerControls(room, members, me),
            ],
          ),
        );
      },
    );
  }

  Widget _playerControls(Room room, List<RoomMember> members, AppUser me) {
    final mine = members.where((m) => m.uid == me.uid).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (mine != null)
          SwitchListTile(
            title: const Text('Hazırım'),
            value: mine.isReady,
            onChanged: _busy ? null : (v) => _run(() => ref.read(roomRepositoryProvider).setReady(room.id, me.uid, v)),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _busy
              ? null
              : () async {
                  if (!await _confirm('Odadan çık', 'Lobiden ayrılmak istediğine emin misin?', 'Çık')) return;
                  _navigated = true;
                  await _run(() => ref.read(roomRepositoryProvider).leaveRoom(room.id, me.uid));
                  if (mounted) context.go(AppRoute.home.path);
                },
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Odadan Çık'),
        ),
      ],
    );
  }

  Widget _narratorControls(Room room, List<RoomMember> members, AppUser me) {
    final roles = ref.watch(gameRolesProvider).value ?? const <GameRole>[];
    final allReady = members.every((m) => m.isReady);
    final rule = RoleDistributor.validate(members.length, room.settings.enabledRoleIds, toRoleDefs(roles));
    final reason = rule ??
        (!allReady ? 'Herkesin "Hazırım" demesi bekleniyor.' : null) ??
        (roles.isEmpty ? 'Karakter rolleri yüklenemedi (başlangıç verisi yüklü mü?).' : null);
    final isAdmin = me.role == SystemRole.admin;
    final botCount = members.where((m) => m.uid.startsWith('bot_')).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (reason != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(reason, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
          ),
        FilledButton.icon(
          onPressed: _busy || reason != null
              ? null
              : () => _run(() async {
                    await ref.read(gameRepositoryProvider).startGame(room: room, members: members, gameRoles: roles);
                  }),
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('Oyunu Başlat'),
        ),
        if (isAdmin) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _busy || members.length >= room.settings.maxPlayers
                ? null
                : () => _run(() => ref.read(roomRepositoryProvider).addBot(room.id, botCount)),
            icon: const Icon(Icons.smart_toy_outlined),
            label: Text('Test botu ekle ($botCount)'),
          ),
        ],
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: _busy
              ? null
              : () async {
                  if (!await _confirm('Odayı kapat', 'Oda kapanacak ve tüm oyuncular çıkarılacak.', 'Kapat')) return;
                  _navigated = true;
                  await _run(() => ref.read(roomRepositoryProvider).closeRoom(room.id));
                  if (mounted) context.go(AppRoute.home.path);
                },
          icon: const Icon(Icons.close_rounded),
          label: const Text('Odayı Kapat'),
        ),
      ],
    );
  }
}

class _CodeCard extends StatelessWidget {
  const _CodeCard({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          children: [
            Text('Oda kodu', style: theme.textTheme.bodySmall),
            const SizedBox(height: 4),
            SelectableText(
              code,
              style: theme.textTheme.displaySmall?.copyWith(
                color: theme.colorScheme.secondary,
                letterSpacing: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: code));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kod kopyalandı')));
                }
              },
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: const Text('Kopyala'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSummary extends ConsumerWidget {
  const _SettingsSummary({required this.room});

  final Room room;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final names = {for (final r in ref.watch(gameRolesProvider).value ?? const <GameRole>[]) r.key: r.name};
    final s = room.settings;
    return ExpansionTile(
      shape: const Border(),
      leading: const Icon(Icons.tune_rounded),
      title: const Text('Oda ayarları'),
      subtitle: Text('Gece ${s.nightSeconds} sn · Gündüz ${s.daySeconds} sn · Oylama ${s.voteSeconds} sn'),
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final k in s.enabledRoleIds) Chip(label: Text(names[k] ?? k)),
            if (s.revealRoleOnDeath) const Chip(label: Text('Ölümde rol açıklanır')),
            if (s.vampireChat) const Chip(label: Text('Vampir fısıltısı')),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
