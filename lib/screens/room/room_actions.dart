import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/app_exception.dart';
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../repositories/room_repository.dart';

/// Odaya katıl ve lobiyi aç (Ana sayfa listesi ve S07 ortak kullanır). FR-ROOM-04
Future<void> joinAndOpenLobby(BuildContext context, WidgetRef ref, Room room, {bool replace = false}) async {
  final user = ref.read(currentUserProvider).value;
  if (user == null) return;
  final messenger = ScaffoldMessenger.of(context);
  try {
    await ref.read(roomRepositoryProvider).joinRoom(room, user);
    if (!context.mounted) return;
    final path = '/room/${room.id}';
    replace ? context.pushReplacement(path) : context.push(path);
  } on AppException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message)));
  }
}
