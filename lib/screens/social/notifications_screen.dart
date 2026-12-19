import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_routes.dart';
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/social_providers.dart';
import '../../repositories/notification_repository.dart';
import '../../repositories/room_repository.dart';
import '../../widgets/state_views/empty_view.dart';
import '../../widgets/state_views/error_view.dart';
import '../../widgets/state_views/loading_view.dart';
import '../room/room_actions.dart';

/// S24 – Bildirimler. FR-NOTIF-01, FR-NOTIF-02 – docs/modules/social.md §3
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  static IconData _icon(NotificationType t) => switch (t) {
        NotificationType.friendRequest => Icons.person_add_alt_1_rounded,
        NotificationType.roomInvite => Icons.meeting_room_rounded,
        NotificationType.newCard => Icons.style_rounded,
        NotificationType.achievement => Icons.military_tech_rounded,
        NotificationType.moderation => Icons.gpp_maybe_rounded,
        NotificationType.system => Icons.campaign_rounded,
      };

  Future<void> _open(BuildContext context, WidgetRef ref, AppNotification n) async {
    final uid = ref.read(currentUserProvider).value?.uid;
    if (uid == null) return;
    if (!n.isRead) await ref.read(notificationRepositoryProvider).markRead(uid, n.id);
    if (!context.mounted) return;
    switch (n.type) {
      case NotificationType.newCard || NotificationType.achievement:
        context.go(AppRoute.cards.path);
      case NotificationType.friendRequest:
        context.push(AppRoute.friends.path);
      case NotificationType.roomInvite:
        final code = n.data['roomCode'] as String?;
        if (code == null) return;
        final room = await ref.read(roomRepositoryProvider).findOpenRoomByCode(code);
        if (!context.mounted) return;
        if (room == null) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bu oda artık açık değil.')));
        } else {
          await joinAndOpenLobby(context, ref, room);
        }
      case NotificationType.moderation || NotificationType.system:
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(notificationsProvider);
    final uid = ref.watch(currentUserProvider).value?.uid;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bildirimler'),
        actions: [
          TextButton(
            onPressed: uid == null ? null : () => ref.read(notificationRepositoryProvider).markAllRead(uid),
            child: const Text('Tümünü okundu say'),
          ),
        ],
      ),
      body: list.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(onRetry: () => ref.invalidate(notificationsProvider)),
        data: (items) => items.isEmpty
            ? const EmptyView(icon: Icons.notifications_none_rounded, title: 'Sessiz bir gece. Yeni bildirim yok.')
            : ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final n = items[i];
                  return Dismissible(
                    key: ValueKey(n.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      color: Theme.of(context).colorScheme.error,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      child: const Icon(Icons.delete_outline_rounded),
                    ),
                    onDismissed: (_) {
                      if (uid != null) ref.read(notificationRepositoryProvider).delete(uid, n.id);
                    },
                    child: ListTile(
                      leading: Icon(_icon(n.type)),
                      title: Text(n.title, style: TextStyle(fontWeight: n.isRead ? FontWeight.normal : FontWeight.bold)),
                      subtitle: Text(n.body),
                      trailing: n.isRead ? null : const Icon(Icons.circle, size: 10),
                      onTap: () => _open(context, ref, n),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
