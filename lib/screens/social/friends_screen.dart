import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/app_exception.dart';
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/room_providers.dart';
import '../../providers/social_providers.dart';
import '../../repositories/notification_repository.dart';
import '../../repositories/social_repository.dart';
import '../../repositories/user_repository.dart';
import '../../widgets/common/avatar_circle.dart';
import '../../widgets/state_views/empty_view.dart';

/// S23 – Arkadaşlar. FR-SOCIAL-05, FR-SOCIAL-06, FR-NOTIF-04 – docs/modules/social.md §4
class FriendsScreen extends ConsumerStatefulWidget {
  const FriendsScreen({super.key});

  @override
  ConsumerState<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends ConsumerState<FriendsScreen> {
  final _search = TextEditingController();
  List<AppUser> _results = const [];
  bool _searching = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _guard(Future<void> Function() f, [String? ok]) async {
    try {
      await f();
      if (ok != null && mounted) _snack(ok);
    } on AppException catch (e) {
      if (mounted) _snack(e.message);
    }
  }

  Future<void> _doSearch() async {
    setState(() => _searching = true);
    await _guard(() async {
      final r = await ref.read(userRepositoryProvider).searchByUsername(_search.text);
      if (mounted) setState(() => _results = r);
    });
    if (mounted) setState(() => _searching = false);
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserProvider).value;
    final friendships = ref.watch(friendshipsProvider).value ?? const <Friendship>[];
    final myRoom = (ref.watch(myNarratedRoomsProvider).value ?? const <Room>[])
        .where((r) => r.status == RoomStatus.open)
        .firstOrNull;
    if (me == null) return const Scaffold();
    String other(Friendship f) => f.userIds.firstWhere((u) => u != me.uid, orElse: () => me.uid);
    final incoming = friendships.where((f) => f.status == FriendshipStatus.pending && f.requesterId != me.uid).toList();
    final outgoing = friendships.where((f) => f.status == FriendshipStatus.pending && f.requesterId == me.uid).toList();
    final friends = friendships.where((f) => f.status == FriendshipStatus.accepted).toList();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Arkadaşlar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _search,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _doSearch(),
            decoration: InputDecoration(
              hintText: 'Kullanıcı adıyla ara',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searching
                  ? const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(strokeWidth: 2))
                  : IconButton(icon: const Icon(Icons.arrow_forward_rounded), onPressed: _doSearch),
              border: const OutlineInputBorder(),
            ),
          ),
          for (final u in _results.where((u) => u.uid != me.uid))
            ListTile(
              leading: AvatarCircle(avatarId: u.avatarId, size: 40),
              title: Text(u.displayName),
              subtitle: Text('@${u.username}'),
              onTap: () => context.push('/profile/${u.uid}'),
              trailing: friendships.any((f) => f.userIds.contains(u.uid))
                  ? const Icon(Icons.check_rounded)
                  : IconButton(
                      tooltip: 'Arkadaş ekle',
                      icon: const Icon(Icons.person_add_alt_1_rounded),
                      onPressed: () => _guard(
                        () => ref.read(socialRepositoryProvider).sendFriendRequest(fromUid: me.uid, toUid: u.uid),
                        'İstek gönderildi',
                      ),
                    ),
            ),
          if (incoming.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Gelen istekler', style: theme.textTheme.titleMedium),
            for (final f in incoming)
              _FriendTile(
                uid: other(f),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Kabul et',
                      icon: const Icon(Icons.check_circle_rounded),
                      onPressed: () => _guard(() => ref.read(socialRepositoryProvider).respondFriendRequest(f.id, accept: true)),
                    ),
                    IconButton(
                      tooltip: 'Reddet',
                      icon: const Icon(Icons.cancel_outlined),
                      onPressed: () => _guard(() => ref.read(socialRepositoryProvider).respondFriendRequest(f.id, accept: false)),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 16),
          Text('Arkadaşların (${friends.length})', style: theme.textTheme.titleMedium),
          if (friends.isEmpty)
            const EmptyView(icon: Icons.group_outlined, title: 'Köy kalabalık ama senin arkadaşın yok… henüz!')
          else
            for (final f in friends)
              _FriendTile(
                uid: other(f),
                trailing: myRoom == null
                    ? null
                    : TextButton(
                        onPressed: () => _guard(
                          () => ref.read(notificationRepositoryProvider).send(
                                other(f),
                                AppNotification(
                                  id: '',
                                  type: NotificationType.roomInvite,
                                  title: '🌙 Oda daveti',
                                  body: '${me.displayName} seni odasına çağırıyor. Kod: ${myRoom.code}',
                                  data: {'roomCode': myRoom.code, 'roomId': myRoom.id},
                                ),
                              ),
                          'Davet gönderildi',
                        ),
                        child: const Text('Davet et'),
                      ),
              ),
          if (outgoing.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Gönderdiğin istekler', style: theme.textTheme.titleSmall),
            for (final f in outgoing) _FriendTile(uid: other(f), trailing: const Text('Bekliyor')),
          ],
        ],
      ),
    );
  }
}

class _FriendTile extends ConsumerWidget {
  const _FriendTile({required this.uid, this.trailing});

  final String uid;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final u = ref.watch(userProvider(uid)).value;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: AvatarCircle(avatarId: u?.avatarId ?? 'avatar_1', size: 40),
      title: Text(u?.displayName ?? '…'),
      subtitle: Text(u == null ? '' : '@${u.username}'),
      trailing: trailing,
      onTap: () => context.push('/profile/$uid'),
    );
  }
}
