import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_providers.dart';
import '../../repositories/user_repository.dart';
import '../../widgets/common/avatar_circle.dart';
import '../../widgets/state_views/loading_view.dart';

/// S19 – Profil Düzenle. FR-SOCIAL-01
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController? _name;
  TextEditingController? _bio;
  String? _avatar;
  bool _saving = false;

  @override
  void dispose() {
    _name?.dispose();
    _bio?.dispose();
    super.dispose();
  }

  Future<void> _save(String uid) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(userRepositoryProvider).updateProfile(
            uid,
            displayName: _name!.text.trim(),
            bio: _bio!.text.trim(),
            avatarId: _avatar,
          );
      if (mounted) context.pop();
    } on AppException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;
    if (user == null) return const Scaffold(body: LoadingView());
    _name ??= TextEditingController(text: user.displayName);
    _bio ??= TextEditingController(text: user.bio ?? '');
    _avatar ??= user.avatarId;

    return Scaffold(
      appBar: AppBar(title: const Text('Profili Düzenle')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(child: AvatarCircle(avatarId: _avatar!, size: 88, selected: true)),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final id in Avatars.ids)
                  InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => setState(() => _avatar = id),
                    child: AvatarCircle(avatarId: id, size: 44, selected: id == _avatar),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Görünen ad', border: OutlineInputBorder()),
              validator: Validators.displayName,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _bio,
              maxLength: 150,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Hakkımda', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _saving ? null : () => _save(user.uid), child: const Text('Kaydet')),
          ],
        ),
      ),
    );
  }
}
