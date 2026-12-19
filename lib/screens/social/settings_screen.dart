import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/router/app_routes.dart';
import '../../core/utils/validators.dart';
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/user_repository.dart';

/// S25 – Ayarlar. FR-SET-01 … FR-SET-04
/// Ayarlar `users.settings` içinde tutulur; böylece cihazlar arası taşınır (tema anında uygulanır).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    if (user == null) return const Scaffold();
    final s = user.settings;
    void save(UserSettings v) => ref.read(userRepositoryProvider).updateSettings(user.uid, v);

    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Gece teması'),
            subtitle: Text(s.theme == 'dark' ? 'Koyu (varsayılan)' : 'Açık – gündüz'),
            value: s.theme == 'dark',
            onChanged: (v) => save(s.copyWith(theme: v ? 'dark' : 'light')),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.volume_up_outlined),
            title: const Text('Ses efektleri'),
            value: s.sound,
            onChanged: (v) => save(s.copyWith(sound: v)),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.vibration_rounded),
            title: const Text('Titreşim'),
            value: s.vibration,
            onChanged: (v) => save(s.copyWith(vibration: v)),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.password_rounded),
            title: const Text('Şifre değiştir'),
            onTap: () => showDialog<void>(context: context, builder: (_) => const _PasswordDialog()),
          ),
          ListTile(
            leading: const Icon(Icons.menu_book_outlined),
            title: const Text('Nasıl Oynanır'),
            onTap: () => context.push(AppRoute.rules.path),
          ),
          AboutListTile(
            icon: const Icon(Icons.info_outline_rounded),
            applicationName: AppStrings.appName,
            applicationVersion: '1.0.0',
            applicationLegalese: 'Mizgin Dicle Alp · Mobil Yazılım Geliştirme dersi projesi (PDD)',
            child: const Text('Hakkında'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout_rounded),
            title: const Text('Çıkış yap'),
            onTap: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ),
    );
  }
}

class _PasswordDialog extends ConsumerStatefulWidget {
  const _PasswordDialog();

  @override
  ConsumerState<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends ConsumerState<_PasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(authRepositoryProvider).changePassword(_current.text, _new.text);
      if (mounted) Navigator.pop(context);
      messenger.showSnackBar(const SnackBar(content: Text('Şifren değiştirildi.')));
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Şifre değiştir'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _current,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Mevcut şifre'),
              validator: (v) => Validators.required(v, 'Mevcut şifre'),
            ),
            TextFormField(
              controller: _new,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Yeni şifre'),
              validator: Validators.password,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Vazgeç')),
        FilledButton(onPressed: _busy ? null : _submit, child: const Text('Değiştir')),
      ],
    );
  }
}
