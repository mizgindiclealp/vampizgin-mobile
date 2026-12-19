import 'package:flutter_test/flutter_test.dart';
import 'package:vampizgin/core/utils/lobby_rules.dart';

import 'game_engine/fixtures.dart';

/// Lobi "Oyunu Başlat" butonunun aktif/pasif durumu – FR-ROOM-08, prompts/11 görev 3
void main() {
  String? reason(int n, {bool ready = true, List<String> enabled = const ['doctor', 'seer']}) =>
      startBlockReason(memberCount: n, enabledRoleIds: enabled, roles: roles, allReady: ready);

  test('5 oyuncu, herkes hazır → buton aktif', () => expect(reason(5), isNull));
  test('4 oyuncu → pasif (en az 5)', () => expect(reason(4), contains('en az 5')));
  test('Hazır olmayan oyuncu var → pasif', () => expect(reason(6, ready: false), contains('Hazırım')));
  test('Roller yüklenmedi → pasif', () {
    expect(
      startBlockReason(memberCount: 6, enabledRoleIds: const [], roles: const {}, allReady: true),
      contains('Karakter rolleri'),
    );
  });
  test('Oyuncu sayısının yetmediği özel roller sayılmaz, başlatmayı engellemez', () {
    final many = ['doctor', 'seer', 'hunter', 'drunk', 'herald', 'jester', 'vampire_lord'];
    expect(reason(5, enabled: many), isNull);
  });
}
