import 'dart:math';

import 'engine_models.dart';

/// Rol dağıtımı – 07-game-rules §2, FR-GAME-01, FR-GAME-02
class RoleDistributor {
  const RoleDistributor();

  static const minPlayers = 5;
  static const maxPlayers = 16;
  static const vampireKey = 'vampire';
  static const villagerKey = 'villager';
  static const vampireLordKey = 'vampire_lord';

  /// Vampir sayısı: floor(n / 4), en az 1.
  static int vampireCount(int players) => max(1, players ~/ 4);

  /// Oyuncu sayısına göre kullanılabilecek özel roller (vampir, köylü ve lord hariç).
  static List<String> specialRolesFor(
    int players,
    List<String> enabledRoleKeys,
    Map<String, RoleDef> roles,
  ) =>
      [
        for (final k in enabledRoleKeys.toSet())
          if (k != vampireKey && k != villagerKey && k != vampireLordKey)
            if (roles[k] case final r? when r.minPlayers <= players) k,
      ];

  /// Ayarlar geçerliyse null, değilse Türkçe hata mesajı (lobi "Başlat" butonu için).
  static String? validate(int players, List<String> enabledRoleKeys, Map<String, RoleDef> roles) {
    if (players < minPlayers) return 'Oyunu başlatmak için en az $minPlayers oyuncu gerekir.';
    if (players > maxPlayers) return 'Bir oyunda en fazla $maxPlayers oyuncu olabilir.';
    final specials = specialRolesFor(players, enabledRoleKeys, roles).length;
    if (specials + vampireCount(players) > players) {
      return 'Seçili özel roller oyuncu sayısından fazla. Birkaç rolü kapat.';
    }
    return null;
  }

  /// Rolleri Fisher–Yates karıştırmasıyla rastgele dağıtır.
  /// Aynı [rng] tohumu → aynı sonuç (testler için deterministik).
  Map<String, Assignment> distribute({
    required List<String> playerIds,
    required List<String> enabledRoleKeys,
    required Map<String, RoleDef> roles,
    required Random rng,
  }) {
    final n = playerIds.length;
    final error = validate(n, enabledRoleKeys, roles);
    if (error != null) throw ArgumentError(error);

    // 1. Rol havuzunu kur
    final pool = <String>[];
    var vampires = vampireCount(n);
    final lord = roles[vampireLordKey];
    if (enabledRoleKeys.contains(vampireLordKey) && lord != null && lord.minPlayers <= n) {
      pool.add(vampireLordKey); // bir vampir yerine (vampir sayısı değişmez)
      vampires--;
    }
    pool.addAll(List.filled(vampires, vampireKey));
    pool.addAll(specialRolesFor(n, enabledRoleKeys, roles));
    while (pool.length < n) {
      pool.add(villagerKey);
    }

    // 2. Oyuncuları karıştır (Fisher–Yates)
    final shuffled = [...playerIds];
    for (var i = shuffled.length - 1; i > 0; i--) {
      final j = rng.nextInt(i + 1);
      final tmp = shuffled[i];
      shuffled[i] = shuffled[j];
      shuffled[j] = tmp;
    }

    // 3. Ata
    final byPlayer = <String, String>{
      for (var i = 0; i < n; i++) shuffled[i]: pool[i],
    };
    final vampireIds = [
      for (final e in byPlayer.entries)
        if ((roles[e.value]?.side ?? Side.village) == Side.vampire) e.key,
    ];

    return {
      for (final id in playerIds)
        id: () {
          final key = byPlayer[id]!;
          final def = roles[key] ?? RoleDef(key: key, side: Side.village);
          return Assignment(
            playerId: id,
            roleKey: key,
            displayRoleKey: def.displayAsRoleKey ?? key,
            side: def.side,
            allies: def.side == Side.vampire ? [...vampireIds.where((v) => v != id)] : const [],
            actionUsesLeft: def.actionUses,
          );
        }(),
    };
  }
}
