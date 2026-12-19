import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../repositories/report_repository.dart';

/// Şikâyet et – FR-SOCIAL-07, docs/modules/social.md §4 madde 4
Future<void> showReportSheet(BuildContext context, {required AppUser target, String? gameId}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ReportSheet(target: target, gameId: gameId),
    );

class _ReportSheet extends ConsumerStatefulWidget {
  const _ReportSheet({required this.target, this.gameId});

  final AppUser target;
  final String? gameId;

  @override
  ConsumerState<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends ConsumerState<_ReportSheet> {
  ReportReason _reason = ReportReason.abuse;
  final _desc = TextEditingController();
  bool _sending = false;

  static const _labels = {
    ReportReason.cheating: 'Hile',
    ReportReason.abuse: 'Hakaret / kötü davranış',
    ReportReason.inappropriateName: 'Uygunsuz isim',
    ReportReason.other: 'Diğer',
  };

  @override
  void dispose() {
    _desc.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final me = ref.read(currentUserProvider).value;
    final text = _desc.text.trim();
    if (me == null) return;
    if (text.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Açıklama en az 10 karakter olmalı.')));
      return;
    }
    setState(() => _sending = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(reportRepositoryProvider).createReport(Report(
            id: '',
            reporterId: me.uid,
            reportedUserId: widget.target.uid,
            gameId: widget.gameId,
            reason: _reason,
            description: text,
            status: ReportStatus.open,
          ));
      if (mounted) Navigator.pop(context);
      messenger.showSnackBar(const SnackBar(content: Text('Şikâyetin moderatörlere iletildi. Teşekkürler.')));
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${widget.target.displayName} kullanıcısını şikâyet et',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          RadioGroup<ReportReason>(
            groupValue: _reason,
            onChanged: (v) => setState(() => _reason = v ?? _reason),
            child: Column(
              children: [
                for (final r in ReportReason.values)
                  RadioListTile<ReportReason>(value: r, title: Text(_labels[r]!), contentPadding: EdgeInsets.zero),
              ],
            ),
          ),
          TextField(
            controller: _desc,
            maxLength: 500,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Ne oldu? (en az 10 karakter)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(onPressed: _sending ? null : _send, child: const Text('Gönder')),
        ],
      ),
    );
  }
}
