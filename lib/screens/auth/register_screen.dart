import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/router/app_routes.dart';
import '../../core/utils/validators.dart';
import '../../repositories/auth_repository.dart';
import '../../widgets/common/avatar_circle.dart';
import 'auth_scaffold.dart';

/// S03 – Kayıt. FR-AUTH-01, FR-AUTH-02, FR-AUTH-07.
/// Kayıt sonrası oturum açılır ve router kullanıcıyı ana sayfaya yönlendirir.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _displayName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String _avatarId = Avatars.ids.first;
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    for (final c in [_username, _displayName, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).register(
            RegisterInput(
              username: _username.text,
              displayName: _displayName.text,
              email: _email.text,
              password: _password.text,
              avatarId: _avatarId,
            ),
          );
    } on AppException catch (e) {
      if (mounted) showErrorSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final eye = IconButton(
      tooltip: _obscure ? 'Şifreyi göster' : 'Şifreyi gizle',
      icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
      onPressed: () => setState(() => _obscure = !_obscure),
    );

    return AuthScaffold(
      title: 'Köye Katıl',
      subtitle: 'Bir avatar seç ve kendini tanıt.',
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUnfocus,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Avatar seçici
            Center(child: AvatarCircle(avatarId: _avatarId, size: 88, selected: true)),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final id in Avatars.ids)
                  Semantics(
                    button: true,
                    selected: id == _avatarId,
                    label: 'Avatar ${Avatars.ids.indexOf(id) + 1}',
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => setState(() => _avatarId = id),
                      child: AvatarCircle(avatarId: id, size: 44, selected: id == _avatarId),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _username,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              decoration: authInput('Kullanıcı adı', Icons.alternate_email_rounded).copyWith(
                helperText: 'Küçük harf, rakam ve _ (3–20 karakter)',
              ),
              validator: Validators.username,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _displayName,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              decoration: authInput('Görünen ad', Icons.badge_outlined),
              validator: Validators.displayName,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: authInput('E-posta', Icons.mail_outline_rounded),
              validator: Validators.email,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _password,
              obscureText: _obscure,
              textInputAction: TextInputAction.next,
              decoration: authInput('Şifre', Icons.lock_outline_rounded, suffix: eye),
              validator: Validators.password,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _confirm,
              obscureText: _obscure,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: authInput('Şifre tekrar', Icons.lock_reset_rounded),
              validator: Validators.confirm(() => _password.text),
            ),
            const SizedBox(height: 24),
            SubmitButton(label: 'Kayıt Ol', loading: _loading, onPressed: _submit),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Zaten hesabın var mı?', style: theme.textTheme.bodyMedium),
                TextButton(
                  onPressed: () => context.go(AppRoute.login.path),
                  child: const Text('Giriş yap'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
