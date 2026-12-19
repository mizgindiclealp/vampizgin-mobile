// Başlangıç (seed) verisi – docs/04-database-design.md §6
// Değerlerin kaynağı: docs/06-authentication-authorization.md §2 (roller, yetkiler)
//                     docs/07-game-rules.md §3 (karakter rolleri), §7 (kartlar), §8 (unvanlar)
// Bu dosya saf veridir; Firestore'a SeedService (lib/services/seed_service.dart) yazar.

import '../../models/models.dart';

abstract final class SeedData {
  // ───────────── Yetkiler (17) – docs/06 §2.2 ─────────────
  static const permissions = <PermissionDef>[
    PermissionDef(key: 'room.create', module: 'room', action: PermissionAction.create, description: 'Oda kurma (anlatıcı olma)'),
    PermissionDef(key: 'room.join', module: 'room', action: PermissionAction.create, description: 'Odaya katılma ve oynama'),
    PermissionDef(key: 'card.read', module: 'card', action: PermissionAction.read, description: 'Kart kataloğunu görme'),
    PermissionDef(key: 'card.create', module: 'card', action: PermissionAction.create, description: 'Kart oluşturma'),
    PermissionDef(key: 'card.update', module: 'card', action: PermissionAction.update, description: 'Kart güncelleme'),
    PermissionDef(key: 'card.delete', module: 'card', action: PermissionAction.delete, description: 'Kartı pasifleştirme'),
    PermissionDef(key: 'card_set.manage', module: 'card', action: PermissionAction.manage, description: 'Kart setlerini yönetme'),
    PermissionDef(key: 'game_role.manage', module: 'game_role', action: PermissionAction.manage, description: 'Karakter rollerini yönetme'),
    PermissionDef(key: 'achievement.manage', module: 'achievement', action: PermissionAction.manage, description: 'Başarımları yönetme'),
    PermissionDef(key: 'user.read_all', module: 'user', action: PermissionAction.read, description: 'Tüm kullanıcıları listeleme'),
    PermissionDef(key: 'user.role_change', module: 'role', action: PermissionAction.update, description: 'Kullanıcı rolünü değiştirme'),
    PermissionDef(key: 'role.manage', module: 'role', action: PermissionAction.manage, description: 'Rol–yetki matrisini düzenleme'),
    PermissionDef(key: 'user.moderate', module: 'user', action: PermissionAction.update, description: 'Uyarma / askıya alma'),
    PermissionDef(key: 'report.create', module: 'report', action: PermissionAction.create, description: 'Şikâyet oluşturma'),
    PermissionDef(key: 'report.manage', module: 'report', action: PermissionAction.manage, description: 'Şikâyetleri inceleme ve sonuçlandırma'),
    PermissionDef(key: 'stats.read', module: 'stats', action: PermissionAction.read, description: 'Sistem istatistiklerini görme'),
    PermissionDef(key: 'season.manage', module: 'season', action: PermissionAction.manage, description: 'Sezon başlatma/bitirme'),
  ];

  // ───────────── Roller (5) – docs/06 §2.1 ve §2.3 matrisi ─────────────
  static const _playerPerms = ['room.create', 'room.join', 'card.read', 'report.create'];

  static const roles = <RoleDef>[
    RoleDef(
      key: 'admin',
      name: 'Sistem Yöneticisi',
      description: 'Tüm sistemi yönetir; kullanıcı, rol, kart ve sezon yönetimi.',
      priority: 100,
      permissions: [
        'room.create', 'room.join', 'card.read', 'card.create', 'card.update', 'card.delete',
        'card_set.manage', 'game_role.manage', 'achievement.manage', 'user.read_all',
        'user.role_change', 'role.manage', 'user.moderate', 'report.create', 'report.manage',
        'stats.read', 'season.manage',
      ],
    ),
    RoleDef(
      key: 'designer',
      name: 'Kart Tasarımcısı',
      description: 'Kartları, kart setlerini, karakter rollerini ve başarımları yönetir.',
      priority: 50,
      permissions: [
        ..._playerPerms,
        'card.create', 'card.update', 'card.delete', 'card_set.manage', 'game_role.manage',
        'achievement.manage',
      ],
    ),
    RoleDef(
      key: 'moderator',
      name: 'Moderatör',
      description: 'Şikâyetleri inceler, kullanıcıları uyarır veya askıya alır.',
      priority: 50,
      permissions: [..._playerPerms, 'user.read_all', 'user.moderate', 'report.manage'],
    ),
    RoleDef(
      key: 'player',
      name: 'Oyuncu',
      description: 'Oda kurar, odaya katılır, oynar ve kart toplar.',
      priority: 10,
      permissions: _playerPerms,
    ),
    RoleDef(
      key: 'spectator',
      name: 'İzleyici',
      description: 'Liderlik tablosu, açık odalar, kart kataloğu ve profilleri yalnızca görüntüler.',
      priority: 0,
      permissions: ['card.read'],
    ),
  ];

  // ───────────── Karakter rolleri (11) – docs/07 §3 ─────────────
  static const gameRoles = <GameRole>[
    GameRole(
      key: 'vampire', name: 'Vampir', team: Team.vampire, appearsAsTeam: Team.vampire,
      winCondition: WinCondition.team, nightAction: NightActionType.bite,
      description: 'Geceleri diğer vampirlerle birlikte bir kurban seçersin. Vampirler birbirini tanır. '
          'Canlı vampir sayısı köylülere eşit olduğunda kazanırsınız.',
      imageAsset: 'assets/roles/vampire.png',
    ),
    GameRole(
      key: 'villager', name: 'Köylü', team: Team.village, appearsAsTeam: Team.village,
      winCondition: WinCondition.team,
      description: 'Özel bir gücün yok ama sesin var. Gündüz tartış, şüphelendiğine oy ver.',
      imageAsset: 'assets/roles/villager.png',
    ),
    GameRole(
      key: 'doctor', name: 'Doktor', team: Team.village, appearsAsTeam: Team.village,
      winCondition: WinCondition.team, nightAction: NightActionType.protect,
      description: 'Her gece bir kişiyi korursun. Aynı kişiyi üst üste iki gece koruyamazsın; '
          'kendini oyun boyunca yalnızca bir kez koruyabilirsin.',
      imageAsset: 'assets/roles/doctor.png',
    ),
    GameRole(
      key: 'seer', name: 'Gözcü', team: Team.village, appearsAsTeam: Team.village,
      winCondition: WinCondition.team, nightAction: NightActionType.inspect,
      description: 'Her gece bir oyuncunun hangi takımda olduğunu öğrenirsin. Bildiklerini dikkatli kullan.',
      imageAsset: 'assets/roles/seer.png',
    ),
    GameRole(
      key: 'hunter', name: 'Avcı', team: Team.village, appearsAsTeam: Team.village,
      winCondition: WinCondition.team,
      description: 'Öldüğün an son kurşununu sıkar, bir oyuncuyu yanında götürürsün.',
      imageAsset: 'assets/roles/hunter.png', minPlayers: 8,
    ),
    GameRole(
      key: 'drunk', name: 'Sarhoş Köylü', team: Team.village, appearsAsTeam: Team.village,
      winCondition: WinCondition.team, nightAction: NightActionType.inspect, displayAsRoleId: 'seer',
      description: 'Kendini Gözcü sanırsın ama sorgu sonuçların yarı yarıya yanlıştır. '
          'Gerçek rolün oyun sonunda açıklanır.',
      imageAsset: 'assets/roles/drunk.png', minPlayers: 8,
    ),
    GameRole(
      key: 'gravedigger', name: 'Mezar Kazıcı', team: Team.village, appearsAsTeam: Team.village,
      winCondition: WinCondition.team, nightAction: NightActionType.dig,
      description: 'Her gece ölmüş bir oyuncunun mezarını kazar, gerçek rolünü öğrenirsin.',
      imageAsset: 'assets/roles/gravedigger.png', minPlayers: 12,
    ),
    GameRole(
      key: 'mukhtar', name: 'Muhtar', team: Team.village, appearsAsTeam: Team.village,
      winCondition: WinCondition.team, voteWeight: 2, isPublic: true,
      description: 'Kimliğin herkese açıktır. Gündüz oylamasında oyun iki sayılır.',
      imageAsset: 'assets/roles/mukhtar.png', minPlayers: 12,
    ),
    GameRole(
      key: 'herald', name: 'Haberci', team: Team.village, appearsAsTeam: Team.village,
      winCondition: WinCondition.team, nightAction: NightActionType.heraldNote, actionUses: 1,
      description: 'Oyun boyunca bir kez, bir oyuncu seçip imzasız bir not yazarsın. '
          'Not ertesi sabah Mizgin gazetesinde "Okur İhbarı" olarak yayımlanır.',
      imageAsset: 'assets/roles/herald.png', minPlayers: 8,
    ),
    GameRole(
      key: 'vampire_lord', name: 'Vampir Lordu', team: Team.vampire, appearsAsTeam: Team.village,
      winCondition: WinCondition.team, nightAction: NightActionType.bite,
      description: 'Vampirlerle birlikte avlanırsın ama Gözcü seni sorguladığında köylü görünürsün.',
      imageAsset: 'assets/roles/vampire_lord.png', minPlayers: 10,
    ),
    GameRole(
      key: 'jester', name: 'Köy Delisi', team: Team.neutral, appearsAsTeam: Team.village,
      winCondition: WinCondition.votedOut,
      description: 'Tek amacın gündüz oylamasıyla asılmak. Başarırsan oyunu tek başına kazanırsın; '
          'gece ısırılırsan kaybedersin.',
      imageAsset: 'assets/roles/jester.png', minPlayers: 8,
    ),
  ];

  // ───────────── Kart seti ve kartlar (13) – docs/07 §7 ─────────────
  static const firstSetId = 'first_night';

  static const cardSet = CardSet(
    id: firstSetId,
    name: 'Köyün İlk Gecesi',
    description: 'Vampizgin köyünde geçen ilk gecenin hatıraları.',
    coverAsset: 'assets/cards/set_first_night.png',
    cardCount: 13,
    rewardAchievementId: 'set_complete_first_night',
  );

  static const cards = <GameCard>[
    GameCard(id: 'village_square', name: 'Köy Meydanı', setId: firstSetId, rarity: Rarity.common,
        awardRule: AwardRule.participation, imageAsset: 'assets/cards/village_square.png',
        lore: 'Her şey burada başlar: fısıltılar, şüpheler ve bir kuyu başında bekleyen sabah.'),
    GameCard(id: 'lord_of_night', name: 'Gecenin Efendisi', setId: firstSetId, rarity: Rarity.rare,
        awardRule: AwardRule.winAsVampire, imageAsset: 'assets/cards/lord_of_night.png', relatedGameRoleId: 'vampire',
        lore: 'Köy uyurken gölgeler onun emrindeydi. Şafak söktüğünde konuşacak kimse kalmamıştı.'),
    GameCard(id: 'dawn_keepers', name: 'Şafağın Bekçileri', setId: firstSetId, rarity: Rarity.common,
        awardRule: AwardRule.winAsVillage, imageAsset: 'assets/cards/dawn_keepers.png',
        lore: 'Meşaleler söndü, kapılar açıldı. Köy bir geceyi daha atlattı.'),
    GameCard(id: 'sneakiest_vampire', name: 'Gecenin En Sinsi Vampiri', setId: firstSetId, rarity: Rarity.epic,
        awardRule: AwardRule.sneakiestVampire, imageAsset: 'assets/cards/sneakiest_vampire.png',
        relatedGameRoleId: 'vampire',
        lore: 'Herkesin gözü önündeydi, kimse ondan şüphelenmedi. Tek bir oy bile almadan kazandı.'),
    GameCard(id: 'saviour_doctor', name: 'Kurtarıcı Doktor', setId: firstSetId, rarity: Rarity.rare,
        awardRule: AwardRule.doctorSave, imageAsset: 'assets/cards/saviour_doctor.png', relatedGameRoleId: 'doctor',
        lore: 'Bir şişe sarımsak suyu, titreyen bir el ve sabaha kadar nöbet. Bir can kurtuldu.'),
    GameCard(id: 'sharp_eyed', name: 'Keskin Gözlü Köylü', setId: firstSetId, rarity: Rarity.rare,
        awardRule: AwardRule.seerFoundVampire, imageAsset: 'assets/cards/sharp_eyed.png', relatedGameRoleId: 'seer',
        lore: 'Gölgelerin arasında iki kırmızı nokta gördü ve gözünü kırpmadı.'),
    GameCard(id: 'last_bullet', name: 'Son Kurşun', setId: firstSetId, rarity: Rarity.epic,
        awardRule: AwardRule.hunterTookVampire, imageAsset: 'assets/cards/last_bullet.png', relatedGameRoleId: 'hunter',
        lore: 'Düşerken bile nişanı şaşmadı. Gümüş kurşun doğru kalbi buldu.'),
    GameCard(id: 'star_of_night', name: 'Gecenin Yıldızı', setId: firstSetId, rarity: Rarity.epic,
        awardRule: AwardRule.mvp, imageAsset: 'assets/cards/star_of_night.png',
        lore: 'Masadaki herkes aynı ismi söyledi. Bu gece sahne onundu.'),
    GameCard(id: 'immortal_villager', name: 'Ölümsüz Köylü', setId: firstSetId, rarity: Rarity.rare,
        awardRule: AwardRule.survivorAllNights, imageAsset: 'assets/cards/immortal_villager.png',
        lore: 'Bütün geceler boyunca kapısını kilitledi, sabahları ilk o çıktı meydana.'),
    GameCard(id: 'last_laughing_fool', name: 'Son Gülen Deli', setId: firstSetId, rarity: Rarity.epic,
        awardRule: AwardRule.jesterWin, imageAsset: 'assets/cards/last_laughing_fool.png', relatedGameRoleId: 'jester',
        lore: 'Herkes ona güldü, herkes ona oy verdi. Sonunda gülen o oldu.'),
    GameCard(id: 'headline', name: 'Manşet', setId: firstSetId, rarity: Rarity.rare,
        awardRule: AwardRule.heraldHit, imageAsset: 'assets/cards/headline.png', relatedGameRoleId: 'herald',
        lore: 'İmzasız bir mektup, tek bir isim. Mizgin gazetesi o sabah tükendi.'),
    GameCard(id: 'masked_lord', name: 'Maskeli Lord', setId: firstSetId, rarity: Rarity.epic,
        awardRule: AwardRule.lordFooledSeer, imageAsset: 'assets/cards/masked_lord.png',
        relatedGameRoleId: 'vampire_lord',
        lore: 'Gözcü ona baktı ve yalnızca dürüst bir köylü gördü. Maske hiç düşmedi.'),
    GameCard(id: 'blood_moon', name: 'Kanlı Ay', setId: firstSetId, rarity: Rarity.legendary,
        awardRule: AwardRule.luckyDrop, dropChance: 0.03, imageAsset: 'assets/cards/blood_moon.png',
        lore: 'Yüzyılda bir doğar. O gece köyde olanlar ne olduğunu hiçbir zaman tam anlatamadı.'),
  ];

  // ───────────── Başarımlar (6) – docs/04 §6 ─────────────
  static const achievements = <Achievement>[
    Achievement(key: 'first_game', name: 'İlk Gece', description: 'İlk oyununu tamamla.',
        conditionType: AchievementCondition.gamesPlayed, conditionValue: 1, xpReward: 10,
        iconAsset: 'assets/cards/ach_first_game.png'),
    Achievement(key: 'first_win', name: 'İlk Zafer', description: 'İlk galibiyetini kazan.',
        conditionType: AchievementCondition.wins, conditionValue: 1, xpReward: 20,
        iconAsset: 'assets/cards/ach_first_win.png'),
    Achievement(key: 'ten_games', name: 'Köyün Müdavimi', description: '10 oyun tamamla.',
        conditionType: AchievementCondition.gamesPlayed, conditionValue: 10, xpReward: 50,
        iconAsset: 'assets/cards/ach_ten_games.png'),
    Achievement(key: 'vampire_master', name: 'Vampir Ustası', description: 'Vampir olarak 5 kez kazan.',
        conditionType: AchievementCondition.winsAsRole, conditionValue: 5, conditionRoleId: 'vampire',
        xpReward: 75, iconAsset: 'assets/cards/ach_vampire_master.png'),
    Achievement(key: 'mvp_3', name: 'Sahnenin Yıldızı', description: '3 kez MVP seçil.',
        conditionType: AchievementCondition.mvpCount, conditionValue: 3, xpReward: 50,
        iconAsset: 'assets/cards/ach_mvp_3.png'),
    Achievement(key: 'set_complete_first_night', name: 'İlk Gecenin Koleksiyoncusu',
        description: '"Köyün İlk Gecesi" setindeki bütün kartları topla.',
        conditionType: AchievementCondition.setComplete, conditionValue: 13, xpReward: 100,
        iconAsset: 'assets/cards/ach_set_first_night.png'),
  ];

  // ───────────── Sezon ─────────────
  static const firstSeasonId = 'season_1';
  static Season firstSeason(DateTime now) => Season(
        id: firstSeasonId,
        name: 'Sezon 1 – Kanlı Ay',
        startsAt: now,
        endsAt: now.add(const Duration(days: 90)),
        status: SeasonStatus.active,
      );

  // ───────────── Unvanlar – docs/07 §8 ─────────────
  /// (minimum seviye, unvan) – büyükten küçüğe aranır.
  static const titles = <(int, String)>[
    (15, 'Vampizgin Efsanesi'),
    (10, 'Gece Avcısı'),
    (6, 'Köy Bekçisi'),
    (3, 'Meraklı Komşu'),
    (1, 'Acemi Köylü'),
  ];
}
