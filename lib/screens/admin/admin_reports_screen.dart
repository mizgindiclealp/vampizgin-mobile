import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/labels.dart';
import '../../models/models.dart';
import '../../providers/admin_providers.dart';
import '../../providers/auth_providers.dart';
import '../../providers/game_providers.dart';
import '../../providers/social_providers.dart';
import '../../repositories/report_repository.dart';
import '../../widgets/common/avatar_circle.dart';
import '../../widgets/state_views/empty_view.dart';
import '../../widgets/state_views/error_view.dart';
import '../../widgets/state_views/loading_view.dart';
import 'admin_common.dart';

String _date(DateTime? d) => d == null
    ? ''
    : '${d.day}.${d.month}.${d.year} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// S32 – Şikâyet Yönetimi. FR-ADMIN-08, FR-ADMIN-09 – docs/modules/admin.md §3
class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: _ReportsAppBar(),
        body: TabBarView(children: [_ReportList(tab: 0), _ReportList(tab: 1), _ReportList(tab: 2)]),
      ),
    );
  }
}

class _ReportsAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _ReportsAppBar();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + kTextTabBarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
        title: const Text('Şikâyetler'),
        bottom: const TabBar(tabs: [Tab(text: 'Açık'), Tab(text: 'İncelemede'), Tab(text: 'Kapalı')]),
      );
}

class _ReportList extends ConsumerWidget {
  const _ReportList({required this.tab});

  final int tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports = ref.watch(reportsProvider(tab));
    return reports.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorView(onRetry: () => ref.invalidate(reportsProvider(tab))),
      data: (list) => list.isEmpty
          ? EmptyView(
              icon: Icons.verified_user_outlined,
              title: tab == 0 ? 'Köy huzurlu – açık şikâyet yok 🕊️' : 'Bu sekmede şikâyet yok',
            )
          : ListView.separated(
              itemCount: list.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (_, i) => _ReportTile(report: list[i]),
            ),
    );
  }
}

class _ReportTile extends ConsumerWidget {
  const _ReportTile({required this.report});

  final Report report;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final from = ref.watch(userProvider(report.reporterId)).value;
    final to = ref.watch(userProvider(report.reportedUserId)).value;
    return ListTile(
      leading: AvatarCircle(avatarId: to?.avatarId ?? 'avatar_1', size: 40),
      title: Text('${from?.displayName ?? '…'} → ${to?.displayName ?? '…'}'),
      subtitle: Text('${Labels.reason(report.reason)} · ${_date(report.createdAt)}'),
      trailing: switch (report.status) {
        ReportStatus.resolved => const TagChip('Çözüldü', color: Color(0xFF4CAF50)),
        ReportStatus.dismissed => const TagChip('Reddedildi', color: Color(0xFF9AA0A6)),
        _ => const Icon(Icons.chevron_right_rounded),
      },
      onTap: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => _ReportDetailSheet(report: report),
      ),
    );
  }
}

class _ReportDetailSheet extends ConsumerWidget {
  const _ReportDetailSheet({required this.report});

  final Report report;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider).value;
    final from = ref.watch(userProvider(report.reporterId)).value;
    final to = ref.watch(userProvider(report.reportedUserId)).value;
    final pastCount = ref.watch(reportCountAgainstProvider(report.reportedUserId)).value;
    final events = report.gameId == null ? null : ref.watch(gameEventsProvider(report.gameId!));
    final theme = Theme.of(context);
    final closed = report.status == ReportStatus.resolved || report.status == ReportStatus.dismissed;
    final protectedTarget = to?.role == SystemRole.admin || to?.uid == me?.uid;
    final repo = ref.read(reportRepositoryProvider);

    Future<void> act(ModerationActionType? action, {Duration? duration, required String title, required String done}) async {
      if (me == null) return;
      final reason = await askReason(
        context,
        title: title,
        message: '${to?.displayName ?? 'Kullanıcı'} hakkında. Kullanıcıya bildirim gider ve denetim kaydı oluşur.',
        initial: Labels.reason(report.reason),
        confirmLabel: 'Onayla',
      );
      if (reason == null || !context.mounted) return;
      final ok = await runAdminAction(
        context,
        () => repo.resolve(
          report: report,
          actorId: me.uid,
          action: action,
          reason: reason,
          suspendUntil: duration == null ? null : DateTime.now().add(duration),
        ),
        success: done,
      );
      if (ok && context.mounted) Navigator.pop(context);
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(Labels.reason(report.reason), style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text('${from?.displayName ?? '…'} (@${from?.username ?? ''}) → ${to?.displayName ?? '…'} (@${to?.username ?? ''})'),
            Text(_date(report.createdAt), style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(report.description.isEmpty ? '(açıklama yok)' : report.description),
              ),
            ),
            const SizedBox(height: 8),
            Text('Bu kullanıcı hakkındaki toplam şikâyet: ${pastCount ?? '…'}'),
            if (to != null && to.status != UserStatus.active) Text('Mevcut durum: ${Labels.status(to.status)}'),
            if (report.resolution != null) Text('Sonuç: ${report.resolution}'),
            if (events != null) ...[
              const SizedBox(height: 16),
              Text('📰 Oyunun olay günlüğü', style: theme.textTheme.titleSmall),
              events.when(
                loading: () => const Padding(padding: EdgeInsets.all(8), child: LinearProgressIndicator()),
                error: (e, _) => const Text('Olay günlüğü okunamadı.'),
                data: (list) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final e in list)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text('Gün ${e.dayNumber}: ${e.text}', style: theme.textTheme.bodySmall),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            if (!closed && protectedTarget)
              const Text('Bu kullanıcı moderasyona tabi değil (admin veya sen). Yalnızca reddedebilirsin.'),
            if (!closed)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (report.status == ReportStatus.open)
                    OutlinedButton.icon(
                      onPressed: me == null
                          ? null
                          : () async {
                              final ok = await runAdminAction(context, () => repo.assignToMe(report.id, me.uid),
                                  success: 'Şikâyeti üstlendin – İncelemede sekmesinde');
                              if (ok && context.mounted) Navigator.pop(context);
                            },
                      icon: const Icon(Icons.assignment_ind_outlined),
                      label: const Text('Üstlen'),
                    ),
                  if (!protectedTarget) ...[
                    FilledButton.tonalIcon(
                      onPressed: () => act(ModerationActionType.warn, title: 'Kullanıcı uyarılsın mı?', done: 'Kullanıcı uyarıldı'),
                      icon: const Icon(Icons.warning_amber_rounded),
                      label: const Text('Uyar'),
                    ),
                    // Duration.zero = kalıcı (null değerli menü öğesi seçilince onSelected çağrılmaz)
                    PopupMenuButton<Duration>(
                      onSelected: (d) => act(
                        ModerationActionType.suspend,
                        duration: d == Duration.zero ? null : d,
                        title: d == Duration.zero ? 'Kalıcı olarak askıya alınsın mı?' : '${d.inDays} gün askıya alınsın mı?',
                        done: 'Kullanıcı askıya alındı',
                      ),
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: Duration(days: 1), child: Text('1 gün')),
                        PopupMenuItem(value: Duration(days: 7), child: Text('7 gün')),
                        PopupMenuItem(value: Duration.zero, child: Text('Kalıcı')),
                      ],
                      child: Chip(
                        avatar: Icon(Icons.block_rounded, color: theme.colorScheme.error),
                        label: const Text('Askıya al ▾'),
                      ),
                    ),
                  ],
                  TextButton.icon(
                    onPressed: () => act(null, title: 'Şikâyet reddedilsin mi?', done: 'Şikâyet reddedildi'),
                    icon: const Icon(Icons.close_rounded),
                    label: const Text('Reddet'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
