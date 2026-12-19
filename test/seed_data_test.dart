import 'package:flutter_test/flutter_test.dart';
import 'package:vampizgin/core/seed/seed_data.dart';
import 'package:vampizgin/models/models.dart';

/// Seed verisinin dokümanlarla tutarlılığı (docs/04 §6, docs/06 §2, docs/07 §3 ve §7)
void main() {
  group('Seed verisi', () {
    test('5 rol, 17 yetki', () {
      expect(SeedData.roles.map((r) => r.key).toSet(),
          {'admin', 'designer', 'moderator', 'player', 'spectator'});
      expect(SeedData.permissions.length, 17);
    });

    test('Rollerdeki her yetki tanımlı', () {
      final keys = SeedData.permissions.map((p) => p.key).toSet();
      for (final r in SeedData.roles) {
        for (final p in r.permissions) {
          expect(keys, contains(p), reason: '${r.key} → $p tanımsız');
        }
      }
    });

    test('Admin tüm yetkilere sahip, spectator yalnızca card.read', () {
      final admin = SeedData.roles.firstWhere((r) => r.key == 'admin');
      expect(admin.permissions.toSet(), SeedData.permissions.map((p) => p.key).toSet());
      final spectator = SeedData.roles.firstWhere((r) => r.key == 'spectator');
      expect(spectator.permissions, ['card.read']);
    });

    test('11 karakter rolü, anahtarlar benzersiz', () {
      expect(SeedData.gameRoles.length, 11);
      expect(SeedData.gameRoles.map((g) => g.key).toSet().length, 11);
    });

    test('Özel rol kuralları (docs/07 §3)', () {
      GameRole r(String k) => SeedData.gameRoles.firstWhere((g) => g.key == k);
      expect(r('vampire_lord').team, Team.vampire);
      expect(r('vampire_lord').appearsAsTeam, Team.village);
      expect(r('jester').team, Team.neutral);
      expect(r('jester').winCondition, WinCondition.votedOut);
      expect(r('herald').actionUses, 1);
      expect(r('mukhtar').voteWeight, 2);
      expect(r('drunk').displayAsRoleId, 'seer');
    });

    test('13 kart, her ödül kuralı tam bir kez', () {
      expect(SeedData.cards.length, 13);
      expect(SeedData.cardSet.cardCount, SeedData.cards.length);
      expect(SeedData.cards.map((c) => c.awardRule).toSet(), AwardRule.values.toSet());
      expect(SeedData.cards.map((c) => c.id).toSet().length, 13);
    });

    test('Kanlı Ay: efsanevi, %3', () {
      final moon = SeedData.cards.firstWhere((c) => c.id == 'blood_moon');
      expect(moon.rarity, Rarity.legendary);
      expect(moon.dropChance, 0.03);
    });

    test('Kartların ilişkili rolleri tanımlı', () {
      final roleKeys = SeedData.gameRoles.map((g) => g.key).toSet();
      for (final c in SeedData.cards.where((c) => c.relatedGameRoleId != null)) {
        expect(roleKeys, contains(c.relatedGameRoleId));
      }
    });

    test('Set başarımı tanımlı', () {
      final ids = SeedData.achievements.map((a) => a.key).toSet();
      expect(ids, contains(SeedData.cardSet.rewardAchievementId));
      expect(SeedData.achievements.length, 6);
    });
  });
}
