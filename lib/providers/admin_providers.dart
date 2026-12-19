import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../repositories/card_repository.dart';
import '../repositories/report_repository.dart';
import '../repositories/role_repository.dart';
import '../repositories/stats_repository.dart';
import '../repositories/user_repository.dart';
import '../services/seed_service.dart';

/// Yönetim panelleri (S27–S32) – docs/modules/admin.md

final systemSummaryProvider = FutureProvider.autoDispose<Map<String, num>>(
  (ref) => ref.watch(statsRepositoryProvider).systemSummary(),
);

final recentGamesProvider = FutureProvider.autoDispose<List<Game>>(
  (ref) => ref.watch(statsRepositoryProvider).recentFinishedGames(),
);

final activeSeasonProvider = StreamProvider.autoDispose<Season?>(
  (ref) => ref.watch(statsRepositoryProvider).watchActiveSeason(),
);

final needsSeedProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(seedServiceProvider).needsSeed(),
);

final allUsersProvider = StreamProvider.autoDispose<List<AppUser>>(
  (ref) => ref.watch(userRepositoryProvider).watchAllUsers(),
);

final rolesProvider = StreamProvider.autoDispose<List<RoleDef>>(
  (ref) => ref.watch(roleRepositoryProvider).watchRoles(),
);

final permissionDefsProvider = FutureProvider.autoDispose<List<PermissionDef>>(
  (ref) => ref.watch(roleRepositoryProvider).getPermissions(),
);

final allSetsProvider = StreamProvider.autoDispose<List<CardSet>>(
  (ref) => ref.watch(cardRepositoryProvider).watchSets(includeInactive: true),
);

final allGameRolesProvider = StreamProvider.autoDispose<List<GameRole>>(
  (ref) => ref.watch(cardRepositoryProvider).watchGameRoles(includeInactive: true),
);

/// S32 sekmeleri: 0 açık, 1 incelemede, 2 kapalı
const reportTabs = <List<ReportStatus>>[
  [ReportStatus.open],
  [ReportStatus.inReview],
  [ReportStatus.resolved, ReportStatus.dismissed],
];

final reportsProvider = StreamProvider.autoDispose.family<List<Report>, int>(
  (ref, tab) => ref.watch(reportRepositoryProvider).watchReports(reportTabs[tab]),
);

final reportCountAgainstProvider = FutureProvider.autoDispose.family<int, String>(
  (ref, uid) => ref.watch(reportRepositoryProvider).countReportsAgainst(uid),
);

final moderationLogsProvider = StreamProvider.autoDispose.family<List<ModerationLog>, String>(
  (ref, uid) => ref.watch(reportRepositoryProvider).watchLogsFor(uid),
);
