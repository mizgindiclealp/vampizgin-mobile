import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../core/utils/validators.dart';
import '../../repositories/auth_repository.dart';
import 'auth_scaffold.dart';

/// S04 – Şifremi Unuttum. FR-AUTH-06
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _loading = false;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).sendPasswordReset(_email.text);
      if (mounted) setState(() => _sent = true);
    } on AppException catch (e) {
      if (mounted) showErrorSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AuthScaffold(
      title: 'Şifremi Unuttum',
      subtitle: 'E-posta adresine bir sıfırlama bağlantısı gönderelim.',
      showBack: true,
      child: _sent
          ? Column(
              children: [
                Icon(Icons.mark_email_read_outlined, size: 56, color: theme.colorScheme.secondary),
                const SizedBox(height: 16),
                Text(
                  'Bu adrese kayıtlı bir hesap varsa sıfırlama bağlantısı gönderildi. '
                  'Gelen kutunu (ve gereksiz klasörünü) kontrol et.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            )
          : Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUnfocus,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    decoration: authInput('E-posta', Icons.alternate_email_rounded),
                    validator: Validators.email,
                  ),
                  const SizedBox(height: 24),
                  SubmitButton(label: 'Bağlantı Gönder', loading: _loading, onPressed: _submit),
                ],
              ),
            ),
    );
  }
}
