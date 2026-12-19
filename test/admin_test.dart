import 'package:flutter_test/flutter_test.dart';
import 'package:vampizgin/core/constants/labels.dart';
import 'package:vampizgin/core/utils/user_status.dart';
import 'package:vampizgin/models/models.dart';
import 'package:vampizgin/screens/admin/admin_game_roles_screen.dart';
import 'package:vampizgin/widgets/cards/game_card_view.dart';

/// Yönetim yardımcıları – prompts/10-admin.md
void main() {
  AppUser user(UserStatus s, [DateTime? until]) => AppUser(
        uid: 'u1', email: 'u1@test.com', username: 'u1', displayName: 'U1',
        role: SystemRole.player, status: s, suspendedUntil: until,
      );

  group('Askı süresi (firestore.rules isActiveUser ile aynı)', () {
    test('aktif kullanıcı askıda değil', () => expect(user(UserStatus.active).isSuspendedNow, isFalse));
    test('kalıcı askı', () => expect(user(UserStatus.suspended).isSuspendedNow, isTrue));
    test('süresi dolmamış askı', () {
      expect(user(UserStatus.suspended, DateTime.now().add(const Duration(days: 1))).isSuspendedNow, isTrue);
    });
    test('süresi dolan askı kendiliğinden biter', () {
      expect(user(UserStatus.suspended, DateTime.now().subtract(const Duration(minutes: 1))).isSuspendedNow, isFalse);
    });
  });

  test('Rol kimliği Türkçe karakterlerden arındırılır', () {
    expect(slugify('Köy Delisi'), 'koy_delisi');
    expect(slugify('  Gece Bekçisi! '), 'gece_bekcisi');
    expect(slugify('Vampir Lordu 2'), 'vampir_lordu_2');
  });

  test('Yeni kart görseli seçilen dosyadan gelir, seed kartları kimlikten', () {
    const fresh = GameCard(
      id: 'abc123', name: 'Kurt Uluması', lore: 'Dolunayda duyulan ses.', setId: 'first_night',
      rarity: Rarity.rare, awardRule: AwardRule.participation, imageAsset: 'assets/cards/wolf_howl.png',
    );
    expect(CardArt.forCard(fresh), '🐺');
    expect(CardArt.assetPaths, contains('assets/cards/blood_moon.png'));
    expect(CardArt.forAsset('assets/cards/bilinmeyen.png'), '🂠');
  });

  test('Her enum değerinin Türkçe etiketi var', () {
    for (final r in SystemRole.values) {
      expect(Labels.role(r), isNotEmpty);
    }
    for (final a in AwardRule.values) {
      expect(Labels.awardRule(a), isNotEmpty);
    }
  });
}
