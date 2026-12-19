import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vampizgin/core/errors/app_exception.dart';
import 'package:vampizgin/core/seed/seed_data.dart';
import 'package:vampizgin/models/models.dart';
import 'package:vampizgin/repositories/card_repository.dart';
import 'package:vampizgin/repositories/report_repository.dart';
import 'package:vampizgin/repositories/role_repository.dart';
import 'package:vampizgin/repositories/social_repository.dart';
import 'package:vampizgin/repositories/stats_repository.dart';
import 'package:vampizgin/services/firestore_service.dart';
import 'package:vampizgin/services/seed_service.dart';

import 'test_helpers.dart';

/// Yönetim ve sosyal repository testleri – prompts/11 · modules/admin.md T-AD-*, modules/social.md
void main() {
  late FirestoreService fs;

  setUp(() async {
    fs = FirestoreService(FakeFirebaseFirestore());
    await SeedService(fs).seedAll();
    for (final u in [testUser('admin1', role: SystemRole.admin), testUser('p1'), testUser('p2')]) {
      await fs.users.doc(u.uid).set(u.toMap());
    }
  });

  Future<AppUser> user(String id) async => AppUser.fromDoc(await fs.users.doc(id).get());

  group('Kartlar (FR-ADMIN-04/05/06)', () {
    test('T-AD-01: tasarımcı yeni kart oluşturur (otomatik kimlik)', () async {
      final repo = FirestoreCardRepository(fs);
      await repo.saveCard(const GameCard(
        id: '', name: 'Kurt Uluması', lore: 'Dolunayda duyulan uzun bir ses.', setId: 'first_night',
        rarity: Rarity.rare, awardRule: AwardRule.participation, imageAsset: 'assets/cards/wolf_howl.png',
      ));
      final cards = await repo.watchCards().first;
      expect(cards.map((c) => c.name), contains('Kurt Uluması'));
      expect(cards, hasLength(SeedData.cards.length + 1));
    });

    test('T-AD-02: pasif kart aktif listeden düşer, tam listede kalır', () async {
      final repo = FirestoreCardRepository(fs);
      await repo.setCardActive('blood_moon', false);
      expect((await repo.watchCards().first).map((c) => c.id), isNot(contains('blood_moon')));
      expect((await repo.watchCards(includeInactive: true).first).map((c) => c.id), contains('blood_moon'));
    });

    test('Temel karakter rolleri (vampir, köylü) pasifleştirilemez', () async {
      final repo = FirestoreCardRepository(fs);
      final vampire = SeedData.gameRoles.firstWhere((r) => r.key == 'vampire');
      await expectLater(repo.saveGameRole(vampire.copyWith(isActive: false)), throwsA(isA<AppException>()));
      final jester = SeedData.gameRoles.firstWhere((r) => r.key == 'jester');
      await repo.saveGameRole(jester.copyWith(isActive: false));
      expect((await repo.watchGameRoles().first).map((r) => r.key), isNot(contains('jester')));
    });
  });

  group('Roller ve yetkiler (FR-ADMIN-02/03)', () {
    test('T-AD-04: rol değişikliği + denetim kaydı + bildirim birlikte yazılır', () async {
      await FirestoreRoleRepository(fs)
          .changeUserRole(actorId: 'admin1', targetUid: 'p1', from: SystemRole.player, to: SystemRole.moderator);
      expect((await user('p1')).role, SystemRole.moderator);
      final logs = (await fs.moderationLogs.get()).docs.map(ModerationLog.fromDoc).toList();
      expect(logs.single.action, ModerationActionType.roleChange);
      expect(logs.single.oldValue, 'player');
      expect(logs.single.newValue, 'moderator');
      expect((await fs.notifications('p1').get()).docs, hasLength(1));
    });

    test('T-AD-06: matris güncellenir; admin rolünden role.manage kaldırılamaz', () async {
      final repo = FirestoreRoleRepository(fs);
      await repo.setRolePermissions('player', ['room.join', 'card.read']);
      final player = (await repo.watchRoles().first).firstWhere((r) => r.key == 'player');
      expect(player.permissions, isNot(contains('room.create')));
      await expectLater(repo.setRolePermissions('admin', ['stats.read']), throwsA(isA<AppException>()));
    });
  });

  group('Şikâyet ve moderasyon (FR-SOCIAL-07, FR-ADMIN-08/09)', () {
    Future<Report> fileReport() async {
      final repo = FirestoreReportRepository(fs);
      await repo.createReport(const Report(
        id: '', reporterId: 'p1', reportedUserId: 'p2', reason: ReportReason.abuse,
        description: 'Sohbette hakaret etti.', status: ReportStatus.open,
      ));
      return (await repo.watchReports([ReportStatus.open]).first).single;
    }

    test('Şikâyet açılır, üstlenilir ve İncelemede sekmesine geçer', () async {
      final repo = FirestoreReportRepository(fs);
      final r = await fileReport();
      await repo.assignToMe(r.id, 'admin1');
      expect(await repo.watchReports([ReportStatus.open]).first, isEmpty);
      expect((await repo.watchReports([ReportStatus.inReview]).first).single.assignedTo, 'admin1');
      expect(await repo.countReportsAgainst('p2'), 1);
    });

    test('T-AD-05: 1 gün askı → kullanıcı askıda, kayıt ve bildirim var; askı kaldırılabilir', () async {
      final repo = FirestoreReportRepository(fs);
      final r = await fileReport();
      await repo.resolve(
        report: r, actorId: 'admin1', action: ModerationActionType.suspend, reason: 'Hakaret',
        suspendUntil: DateTime.now().add(const Duration(days: 1)),
      );
      final banned = await user('p2');
      expect(banned.status, UserStatus.suspended);
      expect(banned.suspendedUntil, isNotNull);
      expect((await repo.watchReports([ReportStatus.resolved, ReportStatus.dismissed]).first).single.status,
          ReportStatus.resolved);
      expect((await fs.notifications('p2').get()).docs.single.data()['type'], 'moderation');

      await repo.unsuspend(actorId: 'admin1', targetUid: 'p2', reason: 'İtiraz kabul');
      final back = await user('p2');
      expect(back.status, UserStatus.active);
      expect(back.suspendedUntil, isNull);
      expect(await repo.watchLogsFor('p2').first, hasLength(2));
    });

    test('Reddedilen şikâyet kullanıcıya dokunmaz', () async {
      final repo = FirestoreReportRepository(fs);
      await repo.resolve(report: await fileReport(), actorId: 'admin1', reason: 'Kanıt yok');
      expect((await user('p2')).status, UserStatus.active);
      expect((await fs.moderationLogs.get()).docs, isEmpty);
    });
  });

  test('FR-ADMIN-11: sezon biter, ilk oyuncular arşivlenir, sezon puanları sıfırlanır', () async {
    await fs.userStats.doc('p1').set(
        const UserStats(uid: 'p1', displayName: 'P1', avatarId: 'avatar_1', xp: 300, seasonXp: 120, seasonWins: 3).toMap());
    await fs.userStats.doc('p2').set(
        const UserStats(uid: 'p2', displayName: 'P2', avatarId: 'avatar_1', xp: 90, seasonXp: 40).toMap());
    final repo = FirestoreStatsRepository(fs);

    await repo.endSeasonAndStartNew(actorId: 'admin1', newSeasonName: 'Sezon 2');

    final old = Season.fromDoc(await fs.seasons.doc(SeedData.firstSeasonId).get());
    expect(old.status, SeasonStatus.ended);
    expect(old.topPlayers.first['uid'], 'p1');
    expect((await repo.watchActiveSeason().first)?.name, 'Sezon 2');
    final p1 = UserStats.fromDoc(await fs.userStats.doc('p1').get());
    expect(p1.seasonXp, 0);
    expect(p1.xp, 300, reason: 'toplam XP korunur');
  });

  test('FR-SOCIAL-05/06: arkadaşlık isteği bildirim oluşturur, kabul edilir', () async {
    final repo = FirestoreSocialRepository(fs);
    await repo.sendFriendRequest(fromUid: 'p1', toUid: 'p2');
    expect((await fs.notifications('p2').get()).docs.single.data()['type'], 'friend_request');
    final id = FirestoreSocialRepository.friendshipId('p1', 'p2');
    await repo.respondFriendRequest(id, accept: true);
    final f = (await repo.watchFriendships('p1').first).single;
    expect(f.status, FriendshipStatus.accepted);
    await expectLater(repo.sendFriendRequest(fromUid: 'p1', toUid: 'p1'), throwsA(isA<AppException>()));
  });
}
