import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/game_providers.dart';
import '../../repositories/game_repository.dart';
import '../../widgets/state_views/error_view.dart';
import '../../widgets/state_views/loading_view.dart';

/// S09 – Rol Gösterimi. FR-GAME-01, FR-GAME-02 – docs/05 §5
/// Kart "basılı tut" ile açılır; yanındaki kişi rolü göremesin diye.
class RoleRevealScreen extends ConsumerStatefulWidget {
  const RoleRevealScreen({super.key, required this.gameId});

  final String gameId;

  @override
  ConsumerState<RoleRevealScreen> createState() => _RoleRevealScreenState();
}

class _RoleRevealScreenState extends ConsumerState<RoleRevealScreen> {
  bool _revealed = false;
  bool _seenOnce = false;

  @override
  Widget build(BuildContext context) {
    final secretAsync = ref.watch(mySecretProvider(widget.gameId));
    final roles = ref.watch(gameRolesByKeyProvider);
    final players = ref.watch(gamePlayersProvider(widget.gameId)).value ?? const <GamePlayer>[];
    final names = {for (final p in players) p.uid: p.displayName};
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Rolün')),
      body: secretAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(onRetry: () => ref.invalidate(mySecretProvider(widget.gameId))),
        data: (secret) {
          if (secret == null) return const ErrorView(message: 'Bu oyunda rolün bulunamadı.');
          final role = roles[secret.displayRoleId];
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    _revealed ? 'Kimse görmesin! 🤫' : 'Kartı görmek için basılı tut',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onLongPressStart: (_) => setState(() {
                      _revealed = true;
                      _seenOnce = true;
                    }),
                    onLongPressEnd: (_) => setState(() => _revealed = false),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: _revealed ? pi : 0),
                      duration: const Duration(milliseconds: 450),
                      curve: Curves.easeInOut,
                      builder: (context, angle, _) {
                        final front = angle > pi / 2;
                        return Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.0015)
                            ..rotateY(angle),
                          child: front
                              ? Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.rotationY(pi),
                                  child: _RoleFace(
                                    name: role?.name ?? secret.displayRoleId,
                                    description: role?.description ?? '',
                                    team: secret.team,
                                    allies: [for (final a in secret.allies) names[a] ?? a],
                                  ),
                                )
                              : const _CardBack(),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 32),
                  FilledButton.icon(
                    onPressed: _seenOnce
                        ? () async {
                            final uid = ref.read(currentUserProvider).value?.uid;
                            if (uid != null) {
                              await ref.read(gameRepositoryProvider).markRoleSeen(widget.gameId, uid);
                            }
                            if (context.mounted) context.pushReplacement('/game/${widget.gameId}');
                          }
                        : null,
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Gördüm'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CardBack extends StatelessWidget {
  const _CardBack();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 260,
      height: 380,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, const Color(0xFF2A0A12)],
        ),
        border: Border.all(color: scheme.secondary, width: 2),
      ),
      alignment: Alignment.center,
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('🌙', style: TextStyle(fontSize: 64)),
          SizedBox(height: 12),
          Text('VAMPİZGİN', style: TextStyle(letterSpacing: 4, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _RoleFace extends StatelessWidget {
  const _RoleFace({required this.name, required this.description, required this.team, required this.allies});

  final String name;
  final String description;
  final Team team;
  final List<String> allies;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isVampire = team == Team.vampire;
    final accent = isVampire ? theme.colorScheme.primary : theme.colorScheme.secondary;
    return Container(
      width: 260,
      height: 380,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: theme.colorScheme.surface,
        border: Border.all(color: accent, width: 3),
      ),
      child: Column(
        children: [
          Text(switch (team) { Team.vampire => '🧛', Team.neutral => '🃏', Team.village => '🏡' },
              style: const TextStyle(fontSize: 56)),
          const SizedBox(height: 8),
          Text(name, style: theme.textTheme.headlineSmall?.copyWith(color: accent), textAlign: TextAlign.center),
          Text(
            switch (team) {
              Team.vampire => 'Vampir takımı',
              Team.neutral => 'Tarafsız – tek başına',
              Team.village => 'Köy takımı',
            },
            style: theme.textTheme.labelMedium,
          ),
          const Divider(height: 24),
          Expanded(
            child: SingleChildScrollView(
              child: Text(description, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
            ),
          ),
          if (allies.isNotEmpty) ...[
            const Divider(),
            Text('Diğer vampirler: ${allies.join(', ')}', textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(color: accent)),
          ],
        ],
      ),
    );
  }
}
