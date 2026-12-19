import 'package:flutter/material.dart';

import '../../core/errors/app_exception.dart';

/// Yönetim ekranlarının ortak yardımcıları.
/// Kural: her yıkıcı işlem onay diyaloğu ister (prompts/10 KISITLAR).

Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Onayla',
  bool destructive = false,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Vazgeç')),
        FilledButton(
          style: destructive ? FilledButton.styleFrom(backgroundColor: Theme.of(c).colorScheme.error) : null,
          onPressed: () => Navigator.pop(c, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Gerekçe isteyen onay diyaloğu. Vazgeçilirse null döner.
Future<String?> askReason(
  BuildContext context, {
  required String title,
  String? message,
  String initial = '',
  String confirmLabel = 'Onayla',
  String fieldLabel = 'Gerekçe',
}) {
  return showDialog<String>(context: context, builder: (_) => _ReasonDialog(title, message, initial, confirmLabel, fieldLabel));
}

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog(this.title, this.message, this.initial, this.confirmLabel, this.fieldLabel);

  final String title;
  final String? message;
  final String initial;
  final String confirmLabel;
  final String fieldLabel;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  late final _c = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.message != null) ...[Text(widget.message!), const SizedBox(height: 12)],
          TextField(
            controller: _c,
            maxLength: 200,
            decoration: InputDecoration(labelText: widget.fieldLabel, border: const OutlineInputBorder()),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Vazgeç')),
        FilledButton(
          onPressed: _c.text.trim().length < 3 ? null : () => Navigator.pop(context, _c.text.trim()),
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

/// İşlemi çalıştırır, sonucu SnackBar ile bildirir.
Future<bool> runAdminAction(BuildContext context, Future<void> Function() action, {String? success}) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    if (success != null) messenger.showSnackBar(SnackBar(content: Text(success)));
    return true;
  } on AppException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message)));
    return false;
  }
}

/// Küçük renkli etiket (rol, durum, nadirlik…)
class TagChip extends StatelessWidget {
  const TagChip(this.label, {super.key, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.secondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withValues(alpha: 0.6)),
      ),
      child: Text(label, style: TextStyle(fontSize: 11, color: c, fontWeight: FontWeight.w600)),
    );
  }
}
