import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../core/utils/room_code.dart';
import '../../repositories/room_repository.dart';
import 'room_actions.dart';

/// S07 – Odaya Katıl. FR-ROOM-04
class JoinRoomScreen extends ConsumerStatefulWidget {
  const JoinRoomScreen({super.key});

  @override
  ConsumerState<JoinRoomScreen> createState() => _JoinRoomScreenState();
}

class _JoinRoomScreenState extends ConsumerState<JoinRoomScreen> {
  final _code = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    final code = RoomCode.normalize(_code.text);
    if (!RoomCode.isValid(code)) {
      setState(() => _error = 'Kod 6 karakter olmalı.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final room = await ref.read(roomRepositoryProvider).findOpenRoomByCode(code);
      if (room == null) {
        setState(() => _error = 'Bu kodla açık bir oda bulunamadı.');
        return;
      }
      if (mounted) await joinAndOpenLobby(context, ref, room, replace: true);
    } on AppException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Odaya Katıl')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(Icons.vpn_key_rounded, size: 56, color: theme.colorScheme.secondary),
                const SizedBox(height: 16),
                Text('Anlatıcının verdiği 6 haneli kodu gir', textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
                const SizedBox(height: 24),
                TextField(
                  controller: _code,
                  autofocus: true,
                  textAlign: TextAlign.center,
                  textCapitalization: TextCapitalization.characters,
                  maxLength: RoomCode.length,
                  style: theme.textTheme.headlineMedium?.copyWith(letterSpacing: 8),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
                    TextInputFormatter.withFunction(
                      (old, value) => value.copyWith(text: value.text.toUpperCase()),
                    ),
                  ],
                  decoration: InputDecoration(
                    hintText: 'ABC234',
                    errorText: _error,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onSubmitted: (_) => _join(),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _loading ? null : _join,
                  child: _loading
                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                      : const Text('Katıl'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
