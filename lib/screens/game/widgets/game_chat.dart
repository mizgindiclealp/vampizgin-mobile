import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/chat_rules.dart';
import '../../../models/models.dart';
import '../../../providers/auth_providers.dart';
import '../../../providers/game_providers.dart';
import '../../../repositories/game_repository.dart';

/// Oyun içi sohbet – AppBar'daki kanal düğmeleri (okunmamış rozetiyle) + sohbet penceresi.
/// Kanallar: 💬 Köy Meydanı (FR-GAME-11), 🦇 Vampir Fısıltısı (FR-GAME-10), 👻 Ölüler (FR-GAME-17).
/// Uzaktan oynarken gündüz tartışması burada yapılır. Backend koruması: firestore.rules (AZ-06).
class GameChatActions extends ConsumerStatefulWidget {
  const GameChatActions({super.key, required this.game, this.isNarrator = false});

  final Game game;
  final bool isNarrator;

  @override
  ConsumerState<GameChatActions> createState() => _GameChatActionsState();
}

class _GameChatActionsState extends ConsumerState<GameChatActions> {
  /// Kanal başına görülen mesaj sayısı (okunmamış rozeti için)
  final _seen = <ChatChannel, int>{};

  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    final uid = ref.watch(currentUserProvider).value?.uid;
    final team = widget.isNarrator ? null : ref.watch(mySecretProvider(g.id)).value?.team;
    final alive = g.aliveIds.contains(uid);
    final channels = ChatRules.readable(game: g, isNarrator: widget.isNarrator, isAlive: alive, team: team);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [for (final c in channels) _button(context, g, c)],
    );
  }

  Widget _button(BuildContext context, Game g, ChatChannel c) {
    final count = ref.watch(chatProvider((gameId: g.id, channel: c))).value?.length ?? 0;
    final unread = count - (_seen[c] ?? 0);
    return IconButton(
      tooltip: ChatRules.title(c),
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text(unread > 9 ? '9+' : '$unread'),
        child: Text(
          switch (c) {
            ChatChannel.public => '💬',
            ChatChannel.vampire => '🦇',
            ChatChannel.dead => '👻',
          },
          style: const TextStyle(fontSize: 20),
        ),
      ),
      onPressed: () async {
        setState(() => _seen[c] = count);
        await showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (_) => GameChatSheet(gameId: g.id, channel: c, isNarrator: widget.isNarrator),
        );
        if (!mounted) return;
        final after = ref.read(chatProvider((gameId: g.id, channel: c))).value?.length ?? count;
        setState(() => _seen[c] = after);
      },
    );
  }
}

class GameChatSheet extends ConsumerStatefulWidget {
  const GameChatSheet({super.key, required this.gameId, required this.channel, this.isNarrator = false});

  final String gameId;
  final ChatChannel channel;
  final bool isNarrator;

  @override
  ConsumerState<GameChatSheet> createState() => _GameChatSheetState();
}

class _GameChatSheetState extends ConsumerState<GameChatSheet> {
  final _text = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final me = ref.read(currentUserProvider).value;
    final t = _text.text.trim();
    if (me == null || t.isEmpty || _sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref.read(gameRepositoryProvider).sendMessage(
            widget.gameId,
            ChatMessage(
              id: '',
              channel: widget.channel,
              senderId: me.uid,
              senderName: me.displayName,
              text: t.length > 300 ? t.substring(0, 300) : t,
            ),
          );
      _text.clear();
    } on AppException catch (e) {
      // Pencerenin içinde göster (SnackBar alt sayfanın arkasında kalır)
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = ref.watch(gameProvider(widget.gameId)).value;
    final me = ref.watch(currentUserProvider).value;
    final team = widget.isNarrator ? null : ref.watch(mySecretProvider(widget.gameId)).value?.team;
    final chat = ref.watch(chatProvider((gameId: widget.gameId, channel: widget.channel)));
    final msgs = chat.value ?? const <ChatMessage>[];
    final canSend = g != null &&
        ChatRules.canWrite(
          channel: widget.channel,
          game: g,
          isNarrator: widget.isNarrator,
          isAlive: g.aliveIds.contains(me?.uid),
          team: team,
        );
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.65,
        child: Column(
          children: [
            Text(ChatRules.title(widget.channel), style: theme.textTheme.titleMedium),
            if (widget.isNarrator)
              Text('Anlatıcı yalnızca okur', style: theme.textTheme.bodySmall),
            if (chat.hasError || _error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Text(
                  _error ?? 'Mesajlar yüklenemedi.',
                  style: TextStyle(color: theme.colorScheme.error),
                  textAlign: TextAlign.center,
                ),
              ),
            Expanded(
              child: msgs.isEmpty
                  ? Center(child: Text(widget.channel == ChatChannel.dead ? 'Mezarlık şimdilik sessiz.' : 'Henüz mesaj yok.'))
                  : ListView(
                      reverse: true,
                      padding: const EdgeInsets.all(12),
                      children: [
                        for (final m in msgs.reversed)
                          Align(
                            alignment: m.senderId == me?.uid ? Alignment.centerRight : Alignment.centerLeft,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                              child: Card(
                                color: m.senderId == me?.uid ? theme.colorScheme.primaryContainer : null,
                                child: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(m.senderName, style: theme.textTheme.labelSmall),
                                      Text(m.text),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
            if (!widget.isNarrator)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _text,
                        enabled: canSend,
                        maxLength: 300,
                        textInputAction: TextInputAction.send,
                        decoration: InputDecoration(
                          hintText: canSend
                              ? (widget.channel == ChatChannel.public ? 'Sence vampir kim?' : 'Yaz…')
                              : ChatRules.lockedHint(widget.channel),
                          counterText: '',
                          border: const OutlineInputBorder(),
                        ),
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                    IconButton(onPressed: canSend && !_sending ? _send : null, icon: const Icon(Icons.send_rounded)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
