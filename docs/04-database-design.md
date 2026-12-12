# 04 – Veritabanı Tasarımı (Cloud Firestore)

> Veritabanı: **Cloud Firestore** (doküman tabanlı, NoSQL). Ders gereksinimindeki "tablo" kavramı yerine **koleksiyon** kullanılır.
> Toplam: **25 koleksiyon** (13 kök koleksiyon + 12 alt koleksiyon).
> Bu doküman `lib/models/` altındaki modellerin ve `firestore.rules` dosyasının **tek kaynağıdır**.

## 1. Genel Kurallar

- Doküman kimlikleri aksi belirtilmedikçe Firestore otomatik kimliğidir.
- Tüm dokümanlarda `createdAt` (Timestamp, sunucu zamanı) bulunur; güncellenebilen dokümanlarda `updatedAt` da bulunur.
- Alan adları `camelCase`, koleksiyon adları `snake_case`.
- Silme işlemleri çoğunlukla **yumuşak silme** ile yapılır (`isActive: false` veya `status`). Böylece geçmiş oyunlar ve kartlar bozulmaz.
- Başka bir dokümana referans `xxxId` (String) alanıyla tutulur. Sık okunan görünen ad gibi bilgiler, okuma maliyetini azaltmak için **denormalize** edilir (ör. `displayName`).

## 2. Koleksiyon Listesi

| # | Koleksiyon | Yol | Modül |
|---|-----------|-----|-------|
| 1 | users | `/users/{uid}` | Kullanıcı |
| 2 | roles | `/roles/{roleId}` | Yetki |
| 3 | permissions | `/permissions/{permissionId}` | Yetki |
| 4 | game_roles | `/game_roles/{gameRoleId}` | İçerik |
| 5 | rooms | `/rooms/{roomId}` | Oda |
| 6 | room_members | `/rooms/{roomId}/members/{uid}` | Oda |
| 7 | games | `/games/{gameId}` | Oyun |
| 8 | game_players | `/games/{gameId}/players/{uid}` | Oyun |
| 9 | game_secrets | `/games/{gameId}/secrets/{uid}` | Oyun |
| 10 | night_actions | `/games/{gameId}/night_actions/{actionId}` | Oyun |
| 11 | votes | `/games/{gameId}/votes/{voteId}` | Oyun |
| 12 | game_events | `/games/{gameId}/events/{eventId}` | Oyun |
| 13 | chat_messages | `/games/{gameId}/messages/{messageId}` | Oyun |
| 14 | mvp_votes | `/games/{gameId}/mvp_votes/{uid}` | Ödül |
| 15 | card_sets | `/card_sets/{setId}` | Kart |
| 16 | cards | `/cards/{cardId}` | Kart |
| 17 | user_cards | `/users/{uid}/cards/{cardId}` | Kart |
| 18 | achievements | `/achievements/{achievementId}` | İlerleme |
| 19 | user_achievements | `/users/{uid}/achievements/{achievementId}` | İlerleme |
| 20 | user_stats | `/user_stats/{uid}` | İlerleme |
| 21 | seasons | `/seasons/{seasonId}` | İlerleme |
| 22 | friendships | `/friendships/{friendshipId}` | Sosyal |
| 23 | notifications | `/users/{uid}/notifications/{notificationId}` | Sosyal |
| 24 | reports | `/reports/{reportId}` | Moderasyon |
| 25 | moderation_logs | `/moderation_logs/{logId}` | Moderasyon |

## 3. İlişki Diyagramı

```
roles ──< permissions (roles.permissions[] → permissions.id)
  │
users ──1:1── user_stats
  │ ├──< user_cards >── cards >── card_sets
  │ ├──< user_achievements >── achievements
  │ └──< notifications
  │
  ├──< friendships >── users
  ├──< reports (reporterId / reportedUserId)
  │
rooms (narratorId → users) ──< room_members (→ users)
  │
  └──< games (roomId)
         ├──< game_players (→ users)
         ├──< game_secrets (→ game_roles)
         ├──< night_actions
         ├──< votes
         ├──< game_events
         ├──< chat_messages
         └──< mvp_votes

seasons ──< user_stats (seasonId)
moderation_logs (→ users, → reports)
```

## 4. Koleksiyon Detayları

### 4.1 `users/{uid}`
Doküman kimliği = Firebase Auth `uid`.

| Alan | Tip | Zorunlu | Açıklama |
|------|-----|---------|----------|
| uid | string | ✓ | Auth uid |
| email | string | ✓ | |
| username | string | ✓ | Benzersiz, küçük harf, 3–20 karakter |
| displayName | string | ✓ | Görünen ad |
| avatarId | string | ✓ | `assets/avatars/` içindeki avatar anahtarı |
| bio | string | | Maks. 150 karakter |
| role | string | ✓ | `admin` \| `designer` \| `moderator` \| `player` \| `spectator`. Varsayılan `player`. **Kullanıcı kendisi değiştiremez.** |
| status | string | ✓ | `active` \| `warned` \| `suspended` |
| suspendedUntil | timestamp | | Askı bitiş tarihi |
| showcaseCardId | string | | Vitrin kartı (→ cards) |
| settings | map | ✓ | `{ theme: 'dark', sound: true, vibration: true }` |
| createdAt / updatedAt | timestamp | ✓ | |

> Benzersiz kullanıcı adı için kayıttan önce `username` alanında sorgu yapılır. (Aynı anda iki kişinin aynı adı alması çok düşük ihtimallidir; ileride gerekirse `usernames/{username}` koleksiyonu eklenebilir.)

### 4.2 `roles/{roleId}`
Doküman kimliği = rol anahtarı (`admin`, `designer`...). Uygulama ilk kurulumda seed edilir.

| Alan | Tip | Açıklama |
|------|-----|----------|
| key | string | `admin` |
| name | string | "Sistem Yöneticisi" |
| description | string | |
| permissions | array\<string\> | `permissions` koleksiyonundaki kimlikler |
| priority | number | 100=admin, 50=designer/moderator, 10=player, 0=spectator |
| isSystem | bool | true ise silinemez |

### 4.3 `permissions/{permissionId}`
Kimlik = yetki anahtarı (`card.create` gibi).

| Alan | Tip | Açıklama |
|------|-----|----------|
| key | string | `card.create` |
| module | string | `card` \| `game_role` \| `user` \| `role` \| `report` \| `room` \| `stats` \| `season` \| `achievement` |
| action | string | `create` \| `read` \| `update` \| `delete` \| `manage` |
| description | string | |

### 4.4 `game_roles/{gameRoleId}`
Oyundaki karakter rolleri. Kimlik = anahtar (`vampire`, `doctor`...).

| Alan | Tip | Açıklama |
|------|-----|----------|
| key | string | `vampire` |
| name | string | "Vampir" |
| team | string | `village` \| `vampire` \| `neutral` |
| appearsAsTeam | string | Gözcü sorgusunda görünen takım (Vampir Lordu ve Köy Delisi için `village`; diğerlerinde `team` ile aynı) |
| winCondition | string | `team` (takımıyla kazanır) \| `voted_out` (Köy Delisi) |
| nightAction | string? | `bite` \| `protect` \| `inspect` \| `dig` \| `herald_note` \| null |
| actionUses | number? | Oyun boyunca kullanım hakkı (Haberci: 1, sınırsız: null) |
| displayAsRoleId | string? | Oyuncuya farklı görünmesi gerekiyorsa (Sarhoş Köylü → `seer`) |
| voteWeight | number | Varsayılan 1, Muhtar 2 |
| isPublic | bool | Kimliği herkese açık mı (Muhtar) |
| description | string | Rol kartında görünen kural metni |
| imageAsset | string | `assets/roles/vampire.png` |
| minPlayers | number | Bu rolün kullanılabileceği min. oyuncu sayısı |
| isActive | bool | |
| createdBy | string | → users |
| createdAt / updatedAt | timestamp | |

### 4.5 `rooms/{roomId}`

| Alan | Tip | Açıklama |
|------|-----|----------|
| code | string | 6 haneli büyük harf/rakam, benzersiz (aktif odalar arasında) |
| narratorId | string | → users (odayı kuran) |
| narratorName | string | Denormalize |
| status | string | `open` \| `in_game` \| `closed` |
| isPublic | bool | Herkese açık odalar ana ekranda listelenir |
| settings | map | `{ maxPlayers: 12, enabledRoleIds: ['doctor','seer'], nightSeconds: 60, daySeconds: 180, voteSeconds: 60, revealRoleOnDeath: false, vampireChat: true }` |
| memberCount | number | Denormalize |
| currentGameId | string? | → games |
| createdAt / updatedAt | timestamp | |

### 4.6 `rooms/{roomId}/members/{uid}`

| Alan | Tip | Açıklama |
|------|-----|----------|
| uid | string | → users |
| displayName | string | |
| avatarId | string | |
| isReady | bool | |
| joinedAt | timestamp | |

### 4.7 `games/{gameId}`

| Alan | Tip | Açıklama |
|------|-----|----------|
| roomId | string | → rooms |
| narratorId | string | → users |
| status | string | `active` \| `paused` \| `finished` \| `abandoned` |
| phase | string | `role_reveal` \| `night` \| `morning` \| `day` \| `voting` \| `mvp_voting` \| `finished` |
| dayNumber | number | 1'den başlar |
| phaseEndsAt | timestamp | Faz sayacı |
| settings | map | Odadan kopyalanır (oyun boyunca sabit) |
| playerIds | array\<string\> | Katılımcılar (kural kontrolleri için) |
| aliveIds | array\<string\> | Canlı oyuncular |
| roleCounts | map | `{ vampire: 2, doctor: 1, villager: 5 }` (herkese açık) |
| winnerTeam | string? | `village` \| `vampire` \| `jester` |
| mvpIds | array\<string\> | |
| rewardsDistributed | bool | Ödüller yazıldı mı (tekrar deneme için) |
| seasonId | string | → seasons |
| startedAt / finishedAt | timestamp | |

### 4.8 `games/{gameId}/players/{uid}` – Herkese açık oyuncu durumu

| Alan | Tip | Açıklama |
|------|-----|----------|
| uid | string | |
| displayName / avatarId | string | |
| isAlive | bool | |
| diedOnDay | number? | |
| deathCause | string? | `bitten` \| `voted` \| `hunter` \| `left` |
| revealedRoleId | string? | Ölümde veya oyun sonunda açıklanan rol |
| hasSeenRole | bool | role_reveal onayı |
| receivedVotesTotal | number | Oyun boyunca aldığı oy (sinsi vampir kartı için) |

### 4.9 `games/{gameId}/secrets/{uid}` – GİZLİ

Yalnızca **sahibi** ve **anlatıcı** okuyabilir.

| Alan | Tip | Açıklama |
|------|-----|----------|
| uid | string | |
| gameRoleId | string | Gerçek rol (→ game_roles) |
| displayRoleId | string | Oyuncuya gösterilen rol (Sarhoş Köylü için `seer`) |
| team | string | |
| allies | array\<string\> | Vampirler için diğer vampir uid'leri |
| privateResults | array\<map\> | `{ day, type: 'inspect'\|'dig', targetId, result }` |
| doctorLastProtectedId | string? | |
| doctorSelfProtectUsed | bool | |
| actionUsesLeft | number? | Kalan kullanım hakkı (Haberci) |
| wasInspectedBySeer | bool | Vampir Lordu kartı için |

### 4.10 `games/{gameId}/night_actions/{actionId}`
Kimlik = `{dayNumber}_{uid}` (her oyuncu her gece 1 aksiyon).

| Alan | Tip | Açıklama |
|------|-----|----------|
| dayNumber | number | |
| actorId | string | |
| actionType | string | `bite` \| `protect` \| `inspect` \| `dig` \| `hunter_shot` \| `herald_note` |
| targetId | string | |
| text | string? | Yalnızca `herald_note` için, maks. 200 karakter |
| createdAt | timestamp | |

### 4.11 `games/{gameId}/votes/{voteId}`
Kimlik = `{dayNumber}_{uid}`.

| Alan | Tip | Açıklama |
|------|-----|----------|
| dayNumber | number | |
| voterId | string | |
| targetId | string? | null = pas |
| weight | number | Anlatıcı sayarken rolden hesaplar; istemci değeri güvenilmez |
| createdAt | timestamp | |

### 4.12 `games/{gameId}/events/{eventId}`
Oyun günlüğü ve Mizgin duyuruları. Herkes okuyabilir, yalnızca anlatıcı yazar.

| Alan | Tip | Açıklama |
|------|-----|----------|
| dayNumber | number | |
| phase | string | |
| type | string | `game_started` \| `mizgin` \| `herald_note` \| `death` \| `saved` \| `vote_result` \| `hunter_shot` \| `game_over` |
| text | string | Hikâyeleştirilmiş metin |
| data | map | `{ victimId, votes: {uid: count} ... }` |
| createdAt | timestamp | |

### 4.13 `games/{gameId}/messages/{messageId}`

| Alan | Tip | Açıklama |
|------|-----|----------|
| channel | string | `public` \| `vampire` \| `dead` |
| senderId / senderName | string | |
| text | string | Maks. 300 karakter |
| createdAt | timestamp | |

### 4.14 `games/{gameId}/mvp_votes/{uid}`

| Alan | Tip |
|------|-----|
| voterId | string |
| targetId | string |
| createdAt | timestamp |

### 4.15 `card_sets/{setId}`

| Alan | Tip | Açıklama |
|------|-----|----------|
| name | string | "Köyün İlk Gecesi" |
| description | string | |
| coverAsset | string | |
| cardCount | number | Denormalize |
| rewardAchievementId | string? | Set tamamlanınca verilen başarım |
| isActive | bool | |
| createdBy | string | |
| createdAt / updatedAt | timestamp | |

### 4.16 `cards/{cardId}`

| Alan | Tip | Açıklama |
|------|-----|----------|
| name | string | "Gecenin En Sinsi Vampiri" |
| lore | string | Kartın hikâyesi |
| setId | string | → card_sets |
| rarity | string | `common` \| `rare` \| `epic` \| `legendary` |
| awardRule | string | `07-game-rules.md` Bölüm 7'deki kurallardan biri |
| dropChance | number? | Yalnızca `lucky_drop` için (0–1) |
| imageAsset | string | `assets/cards/sneaky_vampire.png` |
| relatedGameRoleId | string? | → game_roles |
| isActive | bool | |
| createdBy | string | → users |
| createdAt / updatedAt | timestamp | |

### 4.17 `users/{uid}/cards/{cardId}`
Kimlik = kart kimliği (her karttan 1 doküman, adet `count` ile tutulur).

| Alan | Tip | Açıklama |
|------|-----|----------|
| cardId | string | |
| count | number | Kaç kez kazanıldı |
| firstEarnedAt | timestamp | |
| lastEarnedAt | timestamp | |
| lastGameId | string | Kartın verildiği son oyun (yetki kontrolü için) |
| isNew | bool | Albümde "Yeni" rozeti |

### 4.18 `achievements/{achievementId}`

| Alan | Tip | Açıklama |
|------|-----|----------|
| key | string | `first_win`, `ten_games`, `set_complete_x` |
| name | string | |
| description | string | |
| conditionType | string | `games_played` \| `wins` \| `wins_as_role` \| `set_complete` \| `mvp_count` |
| conditionValue | number | |
| conditionRoleId | string? | |
| xpReward | number | |
| iconAsset | string | |
| isActive | bool | |

### 4.19 `users/{uid}/achievements/{achievementId}`

| Alan | Tip |
|------|-----|
| achievementId | string |
| earnedAt | timestamp |
| gameId | string? |

### 4.20 `user_stats/{uid}`

| Alan | Tip | Açıklama |
|------|-----|----------|
| uid / displayName / avatarId | string | Liderlik tablosu için denormalize |
| xp | number | Toplam |
| level | number | |
| title | string | Unvan |
| gamesPlayed / wins / losses | number | |
| winsByRole | map | `{ vampire: 3, doctor: 1 }` |
| mvpCount | number | |
| seasonId | string | Güncel sezon |
| seasonXp / seasonWins | number | Sezon başında sıfırlanır |
| lastGameId | string? | Son güncellemeyi yapan oyun (yetki kontrolü için) |
| updatedAt | timestamp | |

### 4.21 `seasons/{seasonId}`

| Alan | Tip |
|------|-----|
| name | string ("Sezon 1 – Kanlı Ay") |
| startsAt / endsAt | timestamp |
| status | string (`upcoming` \| `active` \| `ended`) |
| topPlayers | array\<map\> (sezon sonunda arşiv: `{uid, displayName, seasonXp}`) |

### 4.22 `friendships/{friendshipId}`
Kimlik = iki uid'nin alfabetik birleşimi `{uidA}_{uidB}` (tekrarı önler).

| Alan | Tip |
|------|-----|
| userIds | array\<string\> (2 eleman) |
| requesterId | string |
| status | string (`pending` \| `accepted` \| `rejected`) |
| createdAt / updatedAt | timestamp |

### 4.23 `users/{uid}/notifications/{notificationId}`

| Alan | Tip | Açıklama |
|------|-----|----------|
| type | string | `friend_request` \| `room_invite` \| `new_card` \| `achievement` \| `moderation` \| `system` |
| title / body | string | |
| data | map | `{ roomCode, cardId, ... }` |
| isRead | bool | |
| createdAt | timestamp | |

### 4.24 `reports/{reportId}`

| Alan | Tip | Açıklama |
|------|-----|----------|
| reporterId | string | |
| reportedUserId | string | |
| gameId | string? | |
| reason | string | `cheating` \| `abuse` \| `inappropriate_name` \| `other` |
| description | string | |
| status | string | `open` \| `in_review` \| `resolved` \| `dismissed` |
| assignedTo | string? | → users (moderatör) |
| resolution | string? | |
| createdAt / updatedAt | timestamp | |

### 4.25 `moderation_logs/{logId}`
Yalnızca eklenebilir (append-only) denetim kaydı.

| Alan | Tip | Açıklama |
|------|-----|----------|
| actorId | string | İşlemi yapan admin/moderatör |
| targetUserId | string | |
| action | string | `warn` \| `suspend` \| `unsuspend` \| `role_change` |
| reason | string | |
| reportId | string? | |
| oldValue / newValue | string? | Rol değişiminde |
| createdAt | timestamp | |

## 5. Gerekli Bileşik İndeksler

| Koleksiyon | Alanlar | Kullanım |
|-----------|---------|----------|
| rooms | `code ASC, status ASC` | Koda göre katılma |
| rooms | `isPublic ASC, status ASC, createdAt DESC` | Açık odalar listesi |
| games | `playerIds ARRAY_CONTAINS, finishedAt DESC` | Oyun geçmişi |
| user_stats | `seasonId ASC, seasonXp DESC` | Sezon liderlik tablosu |
| reports | `status ASC, createdAt DESC` | Moderasyon listesi |
| cards | `setId ASC, rarity ASC` | Albüm |
| friendships | `userIds ARRAY_CONTAINS, status ASC` | Arkadaş listesi |

## 6. Seed (Başlangıç) Verisi

Uygulama ilk kurulumda `tool/seed.dart` (veya admin ekranındaki "Başlangıç verisini yükle" butonu) ile şunları oluşturur:
- 5 rol + yetki listesi (`06-authentication-authorization.md` matrisi)
- 11 karakter rolü (`07-game-rules.md` Bölüm 3)
- 1 kart seti "Köyün İlk Gecesi" + 13 kart (`07-game-rules.md` Bölüm 7)
- 6 başarım (`first_game`, `first_win`, `ten_games`, `vampire_master` (5 vampir galibiyeti), `mvp_3`, `set_complete_first_night`)
- 1 aktif sezon

## 7. Veri Bütünlüğü Kuralları

1. Bir kullanıcı aynı anda yalnızca bir aktif odada üye olabilir (katılmadan önce kontrol edilir).
2. Oyun başladıktan sonra `games.settings` değişmez.
3. `secrets` dokümanları yalnızca oyun başlarken bir kez oluşturulur; sonradan yalnızca `privateResults` ve doktor alanları güncellenir.
4. Faz geçişleri anlatıcı tarafından **tek batch** içinde yapılır (oyun + oyuncu + olay dokümanları birlikte).
5. Kart, set veya karakter rolü silinmez, `isActive: false` yapılır.
6. Kullanıcı adı benzersizliği kayıttan önce sorgu ile kontrol edilir.
