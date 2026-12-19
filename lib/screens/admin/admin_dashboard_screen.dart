import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/permissions/app_permission.dart';
import '../../models/models.dart';
import '../../providers/admin_providers.dart';
import '../../providers/auth_providers.dart';
import '../../providers/room_providers.dart';
import '../../repositories/stats_repository.dart';
import '../../services/seed_service.dart';
import '../../widgets/state_views/empty_view.dart';
import '../../widgets/state_views/error_view.dart';
import '../../widgets/state_views/loading_view.dart';
import 'admin_common.dart';

/// S27 – Yönetim Paneli / İstatistikler. FR-ADMIN-10, FR-ADMIN-11 – docs/modules/admin.md §3
class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(systemSummaryProvider);
    final isAdmin = ref.watch(currentUserProvider).value?.role == SystemRole.admin;
    final needsSeed = ref.watch(needsSeedProvider).value ?? false;
    final canSeason = ref.watch(hasPermissionProvider(AppPermission.seasonManage));

    void refresh() {
      ref.invalidate(systemSummaryProvider);
      ref.invalidate(recentGamesProvider);
      ref.invalidate(needsSeedProvider);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Yönetim Paneli'),
        actions: [IconButton(tooltip: 'Yenile', onPressed: refresh, icon: const Icon(Icons.refresh_rounded))],
      ),
      body: RefreshIndicator(
        onRefresh: () async => refresh(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (isAdmin && needsSeed) const _SeedCard(),
            summary.when(
              loading: () => const SizedBox(height: 120, child: LoadingView()),
              error: (e, _) => ErrorView(onRetry: refresh),
              data: (s) => _SummaryGrid(s),
            ),
            const SizedBox(height: 16),
            _SeasonCard(canManage: canSeason),
            const SizedBox(height: 16),
            const _Charts(),
          ],
        ),
      ),
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid(this.s);

  final Map<String, num> s;

  @override
  Widget build(BuildContext context) {
    String v(String k) => (s[k] ?? -1) < 0 ? '—' : '${s[k]}';
    final items = [
      ('👥', 'Kullanıcı', v('users')),
      ('🎲', 'Son 7 gün oyun', v('games7d')),
      ('🚪', 'Açık oda', v('openRooms')),
      ('🚩', 'Açık şikâyet', v('openReports')),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 2.1,
      children: [
        for (final (emoji, label, value) in items)
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 26)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(value, style: Theme.of(context).textTheme.titleLarge),
                        Text(label, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _SeasonCard extends ConsumerWidget {
  const _SeasonCard({required this.canManage});

  final bool canManage;

  Future<void> _end(BuildContext context, WidgetRef ref, Season? current) async {
    final uid = ref.read(currentUserProvider).value?.uid;
    if (uid == null) return;
    final nextNo = int.tryParse(current?.id.replaceAll('season_', '') ?? '') ?? 1;
    final name = await askReason(
      context,
      title: 'Sezonu bitir',
      message: 'İlk 10 oyuncu arşivlenir, herkesin sezon puanı sıfırlanır ve yeni sezon başlar. Bu işlem geri alınamaz.',
      fieldLabel: 'Yeni sezonun adı',
      initial: 'Sezon ${nextNo + 1}',
      confirmLabel: 'Bitir ve başlat',
    );
    if (name == null || !context.mounted) return;
    await runAdminAction(
      context,
      () => ref.read(statsRepositoryProvider).endSeasonAndStartNew(actorId: uid, newSeasonName: name),
      success: '🌕 Yeni sezon başladı: $name',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final season = ref.watch(activeSeasonProvider);
    final s = season.value;
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('🏆 Aktif sezon', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              s == null
                  ? (season.isLoading ? '…' : 'Aktif sezon yok')
                  : '${s.name} · bitiş ${s.endsAt.day}.${s.endsAt.month}.${s.endsAt.year}',
            ),
            if (canManage) ...[
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: season.isLoading ? null : () => _end(context, ref, s),
                icon: const Icon(Icons.flag_rounded),
                label: const Text('Sezonu bitir'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Grafikler – son 200 bitmiş oyun istemcide özetlenir (ek grafik paketi yok, yatay/dikey çubuklar).
class _Charts extends ConsumerWidget {
  const _Charts();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final games = ref.watch(recentGamesProvider);
    final roleNames = {for (final r in ref.watch(gameRolesProvider).value ?? const <GameRole>[]) r.key: r.name};
    final theme = Theme.of(context);
    return games.when(
      loading: () => const SizedBox(height: 160, child: LoadingView()),
      error: (e, _) => ErrorView(onRetry: () => ref.invalidate(recentGamesProvider)),
      data: (list) {
        if (list.isEmpty) {
          // T-AD-08
          return const EmptyView(icon: Icons.bar_chart_rounded, title: 'Henüz bitmiş oyun yok – grafikler ilk oyundan sonra dolacak.');
        }
        final wins = <WinnerTeam, int>{for (final t in WinnerTeam.values) t: 0};
        final roles = <String, int>{};
        for (final g in list) {
          if (g.winnerTeam != null) wins[g.winnerTeam!] = wins[g.winnerTeam!]! + 1;
          g.roleCounts.forEach((k, v) => roles[k] = (roles[k] ?? 0) + v);
        }
        final today = DateUtils.dateOnly(DateTime.now());
        final days = [for (var i = 13; i >= 0; i--) today.subtract(Duration(days: i))];
        final perDay = {
          for (final d in days)
            d: list.where((g) => g.finishedAt != null && DateUtils.isSameDay(g.finishedAt, d)).length,
        };
        final topRoles = roles.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
        final avgPlayers = list.fold<int>(0, (a, g) => a + g.playerIds.length) / list.length;
        final avgDays = list.fold<int>(0, (a, g) => a + g.dayNumber) / list.length;

        Widget section(String title, Widget child) => Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text(title, style: theme.textTheme.titleMedium), const SizedBox(height: 12), child],
                ),
              ),
            );

        return Column(
          children: [
            section(
              '⚔️ Kazanan taraf (son ${list.length} oyun)',
              Column(children: [
                _HBar('🏘️ Köy', wins[WinnerTeam.village]!, list.length, const Color(0xFF4CAF50)),
                _HBar('🧛 Vampir', wins[WinnerTeam.vampire]!, list.length, const Color(0xFFC62828)),
                _HBar('🃏 Köy Delisi', wins[WinnerTeam.jester]!, list.length, const Color(0xFFE8B04B)),
              ]),
            ),
            section('📅 Günlük oyun (son 14 gün)', _DailyBars(days: days, values: perDay)),
            section(
              '🎭 En çok oynanan roller',
              Column(children: [
                for (final e in topRoles.take(5))
                  _HBar(roleNames[e.key] ?? e.key, e.value, topRoles.first.value, theme.colorScheme.secondary, showPercent: false),
              ]),
            ),
            section(
              '📊 Ortalamalar',
              Text('Oyun başına ${avgPlayers.toStringAsFixed(1)} oyuncu · ${avgDays.toStringAsFixed(1)} gün'),
            ),
          ],
        );
      },
    );
  }
}

class _HBar extends StatelessWidget {
  const _HBar(this.label, this.value, this.total, this.color, {this.showPercent = true});

  final String label;
  final int value;
  final int total;
  final Color color;
  final bool showPercent;

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : value / total;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(width: 110, child: Text(label, overflow: TextOverflow.ellipsis)),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(value: ratio, minHeight: 14, color: color, backgroundColor: color.withValues(alpha: 0.15)),
            ),
          ),
          SizedBox(
            width: 56,
            child: Text(showPercent ? '%${(ratio * 100).round()}' : '$value', textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}

class _DailyBars extends StatelessWidget {
  const _DailyBars({required this.days, required this.values});

  final List<DateTime> days;
  final Map<DateTime, int> values;

  @override
  Widget build(BuildContext context) {
    final maxV = values.values.fold<int>(1, (a, b) => b > a ? b : a);
    final c = Theme.of(context).colorScheme.primary;
    return SizedBox(
      height: 130,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final d in days)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (values[d]! > 0) Text('${values[d]}', style: const TextStyle(fontSize: 10)),
                    Container(
                      height: 90 * values[d]! / maxV + 2,
                      decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3)),
                    ),
                    const SizedBox(height: 4),
                    Text('${d.day}', style: const TextStyle(fontSize: 9)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Başlangıç verisi (yalnızca admin, yalnızca koleksiyonlar boşken) – Prompt 02'den taşındı.
class _SeedCard extends ConsumerStatefulWidget {
  const _SeedCard();

  @override
  ConsumerState<_SeedCard> createState() => _SeedCardState();
}

class _SeedCardState extends ConsumerState<_SeedCard> {
  bool _loading = false;

  Future<void> _seed() async {
    final ok = await confirmAction(
      context,
      title: 'Başlangıç verisi yüklensin mi?',
      message: '5 rol, 17 yetki, 11 karakter rolü, 1 kart seti, 13 kart, 6 başarım ve 1 sezon Firestore\'a yazılacak.',
      confirmLabel: 'Yükle',
    );
    if (!ok || !mounted) return;
    setState(() => _loading = true);
    await runAdminAction(context, () => ref.read(seedServiceProvider).seedAll(), success: 'Başlangıç verisi yüklendi 🃏');
    if (!mounted) return;
    setState(() => _loading = false);
    ref.invalidate(needsSeedProvider);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        leading: const Icon(Icons.cloud_upload_outlined),
        title: const Text('Başlangıç verisini yükle'),
        subtitle: const Text('Veritabanı boş · roller, kartlar, karakter rolleri'),
        trailing: _loading
            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5))
            : const Icon(Icons.chevron_right),
        onTap: _loading ? null : _seed,
      ),
    );
  }
}
