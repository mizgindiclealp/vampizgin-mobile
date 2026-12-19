import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../models/models.dart';
import '../../../providers/auth_providers.dart';
import '../../../providers/game_providers.dart';
import '../../../repositories/game_repository.dart';

/// Vampir fısıltısı – yalnız vampirlere görünür, gece yazılabilir. FR-GAME-10
/// Kurallar (firestore.rules messages) aynı koşulları backend'de de uygular (AZ-06).
class VampireChatButton extends ConsumerWidget {
  const VampireChatButton({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final secret = ref.watch(mySecretProvider(game.id)).value;
    if (!game.settings.vampireChat || secret?.team != Team.vampire) return const SizedBox.shrink();
    return FloatingActionButton.extended(
      heroTag: 'vampire-chat',
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => _ChatSheet(game: game),
      ),
      icon: const Text('🦇'),
      label: const Text('Fısıltı'),
    );
  }
}

class _ChatSheet extends ConsumerStatefulWidget {
  const _ChatSheet({required this.game});

  final Game game;

  @override
  ConsumerState<_ChatSheet> createState() => _ChatSheetState();
}

class _ChatSheetState extends ConsumerState<_ChatSheet> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final me = ref.read(currentUserProvider).value;
    final t = _text.text.trim();
    if (me == null || t.isEmpty) return;
    try {
      await ref.read(gameRepositoryProvider).sendMessage(
            widget.game.id,
            ChatMessage(
              id: '',
              channel: ChatChannel.vampire,
              senderId: me.uid,
              senderName: me.displayName,
              text: t.length > 300 ? t.substring(0, 300) : t,
            ),
          );
      _text.clear();
    } on AppException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    final me = ref.watch(currentUserProvider).value;
    final msgs = ref.watch(chatProvider((gameId: g.id, channel: ChatChannel.vampire))).value ?? const <ChatMessage>[];
    final canSend = g.phase == GamePhase.night && g.aliveIds.contains(me?.uid);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Column(
          children: [
            Text('🦇 Vampir Fısıltısı', style: Theme.of(context).textTheme.titleMedium),
            Expanded(
              child: msgs.isEmpty
                  ? const Center(child: Text('Henüz fısıltı yok.'))
                  : ListView(
                      reverse: true,
                      padding: const EdgeInsets.all(12),
                      children: [
                        for (final m in msgs.reversed)
                          Align(
                            alignment: m.senderId == me?.uid ? Alignment.centerRight : Alignment.centerLeft,
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(m.senderName, style: Theme.of(context).textTheme.labelSmall),
                                    Text(m.text),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      enabled: canSend,
                      maxLength: 300,
                      decoration: InputDecoration(
                        hintText: canSend ? 'Kimi seçelim?' : 'Yalnızca gece fısıldayabilirsin',
                        counterText: '',
                        border: const OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  IconButton(onPressed: canSend ? _send : null, icon: const Icon(Icons.send_rounded)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
