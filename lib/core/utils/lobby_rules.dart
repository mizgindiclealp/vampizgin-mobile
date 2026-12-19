import '../../game_engine/game_engine.dart' as eng;

/// Lobi "Oyunu Başlat" butonunun neden pasif olduğu (null = başlatılabilir).
/// FR-ROOM-08 – docs/modules/room-lobby.md §4. Saf fonksiyon: widget testinden bağımsız test edilir.
String? startBlockReason({
  required int memberCount,
  required List<String> enabledRoleIds,
  required Map<String, eng.RoleDef> roles,
  required bool allReady,
}) {
  if (roles.isEmpty) return 'Karakter rolleri yüklenemedi (başlangıç verisi yüklü mü?).';
  return eng.RoleDistributor.validate(memberCount, enabledRoleIds, roles) ??
      (!allReady ? 'Herkesin "Hazırım" demesi bekleniyor.' : null);
}
