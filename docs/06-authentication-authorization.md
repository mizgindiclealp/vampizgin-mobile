# 06 – Kimlik Doğrulama ve Yetkilendirme

> **Temel ilke:** Yetkilendirme yalnızca arayüzde buton gizleyerek yapılmaz. Arayüz kontrolü kullanıcı deneyimi içindir; **asıl güvenlik Firestore Security Rules ile backend'de sağlanır** (`/firestore.rules`).

## 1. Kimlik Doğrulama (Authentication)

| Konu | Karar |
|------|-------|
| Sağlayıcı | Firebase Authentication – E-posta/Şifre |
| Şifre kuralı | En az 8 karakter, en az 1 harf ve 1 rakam (istemcide doğrulanır; Firebase min. 6 zorunlu kılar) |
| Kayıt akışı | `createUserWithEmailAndPassword` → `users/{uid}` dokümanı (`role: 'player'`, `status: 'active'`) → `user_stats/{uid}` dokümanı. İkisi tek batch ile yazılır. |
| Giriş | `signInWithEmailAndPassword` → `users/{uid}` okunur → `status` kontrolü → yönlendirme |
| Oturum | Firebase Auth oturumu cihazda saklar. `authStateChanges()` stream'i `go_router` `redirect` ile dinlenir. |
| Çıkış | `signOut()` → tüm Riverpod kullanıcı provider'ları sıfırlanır → `/login` |
| Şifre sıfırlama | `sendPasswordResetEmail` |
| Askıya alınmış kullanıcı | Giriş yapabilir ama yalnızca "Hesabın askıda" bilgi ekranını, profilini ve bildirimlerini görür. Kurallar oda kurma/katılma/oyun yazma işlemlerini engeller. |
| Hata mesajları | Firebase hata kodları Türkçe mesajlara çevrilir (`user-not-found` / `wrong-password` → "E-posta veya şifre hatalı" – hangi alanın hatalı olduğu söylenmez). |

## 2. Rol Modeli

İki katmanlı yetki modeli vardır:

1. **Sistem rolleri** (`users.role`) – uygulamanın neyine erişileceğini belirler.
2. **Oda/oyun bağlamındaki roller** – `rooms.narratorId` (anlatıcı), `games.playerIds` (oyuncu) ve gizli karakter rolü (`secrets`). Oyun içindeki yetkiler bu bağlama göre belirlenir.

### 2.1 Sistem Rolleri

| Rol | Ad | Açıklama | Nasıl atanır |
|-----|----|----------|--------------|
| `admin` | Sistem Yöneticisi | Her şeye erişir. | İlk admin Firebase Console'dan elle atanır; sonrakiler admin panelinden. |
| `designer` | Kart Tasarımcısı | Kart, kart seti, karakter rolü ve başarım içeriğini yönetir. Oyun da oynar. | Admin atar |
| `moderator` | Moderatör | Şikâyetleri yönetir, kullanıcı uyarır/askıya alır. Oyun da oynar. | Admin atar |
| `player` | Oyuncu | Oda kurar/katılır, oynar, kart toplar. | Kayıtta varsayılan |
| `spectator` | İzleyici | Liderlik tablosu, açık odalar, kart kataloğu ve profilleri yalnızca görüntüler. | Admin atar (ör. misafir/demo hesapları) |

### 2.2 Yetki Listesi (`permissions`)

| Yetki | Modül | Açıklama |
|-------|-------|----------|
| `room.create` | room | Oda kurma (anlatıcı olma) |
| `room.join` | room | Odaya katılma ve oynama |
| `card.read` | card | Kart kataloğunu görme |
| `card.create` | card | Kart oluşturma |
| `card.update` | card | Kart güncelleme |
| `card.delete` | card | Kartı pasifleştirme |
| `card_set.manage` | card | Kart setlerini yönetme |
| `game_role.manage` | game_role | Karakter rollerini yönetme |
| `achievement.manage` | achievement | Başarımları yönetme |
| `user.read_all` | user | Tüm kullanıcıları listeleme |
| `user.role_change` | role | Kullanıcı rolünü değiştirme |
| `role.manage` | role | Rol–yetki matrisini düzenleme |
| `user.moderate` | user | Uyarma / askıya alma |
| `report.create` | report | Şikâyet oluşturma |
| `report.manage` | report | Şikâyetleri inceleme ve sonuçlandırma |
| `stats.read` | stats | Sistem istatistiklerini görme |
| `season.manage` | season | Sezon başlatma/bitirme |

### 2.3 Rol – Yetki Matrisi

| Yetki | admin | designer | moderator | player | spectator |
|-------|:-----:|:--------:|:---------:|:------:|:---------:|
| room.create | ✓ | ✓ | ✓ | ✓ | – |
| room.join | ✓ | ✓ | ✓ | ✓ | – |
| card.read | ✓ | ✓ | ✓ | ✓ | ✓ |
| card.create | ✓ | ✓ | – | – | – |
| card.update | ✓ | ✓ | – | – | – |
| card.delete | ✓ | ✓ | – | – | – |
| card_set.manage | ✓ | ✓ | – | – | – |
| game_role.manage | ✓ | ✓ | – | – | – |
| achievement.manage | ✓ | ✓ | – | – | – |
| user.read_all | ✓ | – | ✓ | – | – |
| user.role_change | ✓ | – | – | – | – |
| role.manage | ✓ | – | – | – | – |
| user.moderate | ✓ | – | ✓ | – | – |
| report.create | ✓ | ✓ | ✓ | ✓ | – |
| report.manage | ✓ | – | ✓ | – | – |
| stats.read | ✓ | – | – | – | – |
| season.manage | ✓ | – | – | – | – |

Bu matris `roles/{roleId}.permissions` dizilerinde **merkezi olarak** tutulur. Hem uygulama hem Security Rules aynı veriyi okur. Admin, S28 ekranından matrisi güncelleyebilir (`role.manage`).

### 2.4 Oyun Bağlamındaki Yetkiler (CRUD)

| Kaynak | Create | Read | Update | Delete |
|--------|--------|------|--------|--------|
| rooms | `room.create` yetkisi olan, `narratorId == kendisi` | Giriş yapmış herkes | Anlatıcı | – (status: closed) |
| room_members | Kendisi (oda `open` ve dolu değilse) | Giriş yapmış herkes | Kendisi (isReady) | Kendisi veya anlatıcı |
| games | Oda anlatıcısı | Katılımcılar + anlatıcı + `stats.read` (admin) | Yalnızca anlatıcı | – |
| game_players | Anlatıcı | Katılımcılar + anlatıcı | Anlatıcı; oyuncu yalnızca kendi `hasSeenRole` alanı | – |
| game_secrets | Anlatıcı | **Yalnızca sahibi + anlatıcı** | Anlatıcı | – |
| night_actions | Canlı oyuncu, kendi adına, faz `night` iken | Kendisi + anlatıcı | Kendisi, faz bitmeden | – |
| votes | Canlı oyuncu, kendi adına, faz `voting` iken | Kendisi + anlatıcı | Kendisi, faz bitmeden | – |
| game_events | Anlatıcı | Katılımcılar + anlatıcı | – | – |
| chat_messages | `public`: canlı oyuncu · `vampire`: canlı vampir · `dead`: ölü oyuncu | Kanala göre aynı kurallar (anlatıcı hepsini okur) | – | – |
| mvp_votes | Katılımcı, kendi adına, faz `mvp_voting` iken | Kendisi + anlatıcı | – | – |
| user_cards | Anlatıcı (oyun `finished`, oyuncu katılımcı) | Herkes (profil vitrini) | Anlatıcı (count++) · sahibi (yalnızca `isNew`) | – |
| user_stats | Kayıtta kendisi (sıfır değerlerle) | Herkes | Anlatıcı (oyun sonunda, katılımcı için) | – |

## 3. Arayüz Katmanında Yetki Kontrolü

```dart
// core/permissions/permission_checker.dart
enum AppPermission { roomCreate, roomJoin, cardCreate, /* ... */ }

final currentPermissionsProvider = StreamProvider<Set<AppPermission>>(...);
// users/{uid}.role → roles/{role}.permissions dinlenir

// Kullanım:
if (ref.watch(hasPermissionProvider(AppPermission.cardCreate))) { ... }
```

- **Ekran bazında:** `go_router` `redirect` fonksiyonu rota için gereken yetkiyi kontrol eder; yoksa `/home` + "Bu sayfaya erişim yetkin yok" uyarısı.
- **Menü bazında:** Drawer'daki yönetim bağlantıları yalnızca ilgili yetki varsa görünür.
- **İşlem bazında:** Düzenle/sil butonları yetkiye göre gösterilir. Buna rağmen backend reddederse (`permission-denied`) kullanıcıya "Bu işlem için yetkin yok" gösterilir.

## 4. Backend Katmanında Yetki Kontrolü (Security Rules)

Kuralların tam hâli: `/firestore.rules`. Ana yardımcı fonksiyonlar:

```
function signedIn()       { return request.auth != null; }
function me()             { return get(/databases/$(database)/documents/users/$(request.auth.uid)).data; }
function isActiveUser()   { return signedIn() && me().status != 'suspended'; }
function hasPerm(p)       { return isActiveUser() &&
                              get(/databases/$(database)/documents/roles/$(me().role)).data.permissions.hasAny([p]); }
function isNarrator(gid)  { return get(/databases/$(database)/documents/games/$(gid)).data.narratorId == request.auth.uid; }
function isPlayer(gid)    { return request.auth.uid in get(/databases/$(database)/documents/games/$(gid)).data.playerIds; }
function isAlive(gid)     { return request.auth.uid in get(/databases/$(database)/documents/games/$(gid)).data.aliveIds; }
```

Kritik kurallar:
0. **Admin istisnası:** `hasPerm()` kullanıcının rolü `admin` ise `roles` dokümanına bakmadan `true` döner. Böylece ilk kurulumda (roller henüz yokken) admin başlangıç verisini yazabilir.
0. **Batch yazmaları:** Anlatıcının oyun başlatma/faz geçişi batch'lerinde alt dokümanlar (`players`, `secrets`, `events`) için `getAfter()` kullanılır; aynı batch'te oluşturulan oyun dokümanı da görülür.
1. Kullanıcı kendi `users` dokümanında `role`, `status`, `suspendedUntil` alanlarını **değiştiremez**.
2. `game_secrets` dokümanını yalnızca sahibi ve anlatıcı okuyabilir.
3. Oyuncu yalnızca kendi `uid`'si ile ve doğru fazda aksiyon/oy yazabilir.
4. `moderation_logs` yalnızca eklenebilir; güncellenemez, silinemez.
5. Kart/rol/başarım içeriğini yalnızca ilgili yetkiye sahip kullanıcılar yazabilir.

## 4.1 Geliştirme: Test Botları

Oyunu tek kişiyle test edebilmek için **yalnızca admin** olan bir anlatıcı lobiye `bot_1`, `bot_2`… kimlikli sahte oyuncular ekleyebilir ve oyun sırasında onlar adına gece aksiyonu / oy / MVP oyu gönderebilir (`isBotId`, `isBotDriver` kuralları). Gerçek kullanıcılar adına hamle yapılamaz; admin olmayan anlatıcı bot ekleyemez (test_rules: "Test botları"). Teslim öncesi bu istisna kaldırılabilir veya admin'e özel bırakılabilir.

## 5. Bilinen Sınırlamalar ve Önlemler

| Sınırlama | Açıklama | Önlem |
|-----------|----------|-------|
| Anlatıcı hilesi | Oyun mantığı anlatıcının cihazında çalıştığı için kötü niyetli bir anlatıcı sahte oyunla arkadaşlarına kart verebilir. | Kurallar en az 5 katılımcı ve `finished` durumu ister; şikâyet sistemi; ileride mantık Cloud Functions'a taşınabilir (game_engine saf Dart). |
| Anlatıcı rolleri görür | Oyunun doğası gereği anlatıcı tüm rolleri bilir. | Anlatıcı oynamaz; bu bir özellik, açık değil. |
| Rules içinde `get()` maliyeti | Her kontrol ek okuma yapar. | Yardımcı fonksiyonlar sınırlı kullanılır; oyun içi kontrollerde `games` dokümanı tek seferde okunur. |

## 6. Test Senaryoları (Yetki)

| # | Senaryo | Beklenen |
|---|---------|----------|
| AZ-01 | `player` kullanıcı `cards` koleksiyonuna yazmaya çalışır | `permission-denied` |
| AZ-02 | Kullanıcı kendi `role` alanını `admin` yapmaya çalışır | `permission-denied` |
| AZ-03 | Oyuncu başka oyuncunun `secrets` dokümanını okur | `permission-denied` |
| AZ-04 | Ölü oyuncu oy vermeye çalışır | `permission-denied` |
| AZ-05 | Oyuncu başka biri adına gece aksiyonu yazar | `permission-denied` |
| AZ-06 | Köylü `vampire` kanalını okur | `permission-denied` |
| AZ-07 | `designer` kart oluşturur | Başarılı |
| AZ-08 | `moderator` kullanıcıyı askıya alır, log yazılır | Başarılı |
| AZ-09 | Askıdaki kullanıcı oda kurar | `permission-denied` |
| AZ-10 | `spectator` yönetim rotasına gider | Ana sayfaya yönlendirilir |
| AZ-11 | Anlatıcı olmayan oyuncu `games.phase` değiştirir | `permission-denied` |
| AZ-12 | `moderation_logs` kaydı silinmeye çalışılır | `permission-denied` |

Bu testler `test_rules/rules.test.mjs` içinde Firebase Emulator + `@firebase/rules-unit-testing` ile otomatik çalışır:

```
cd test_rules && npm install && cd ..
firebase emulators:exec --only firestore "npm --prefix test_rules test"
```

AZ-10 (arayüz yönlendirmesi) bir backend kuralı olmadığı için Prompt 04'te widget/elle test edilir. Ek testler: admin seed istisnası, kayıt kısıtları, tek batch ile oyun başlatma, kart ödülü yetkisi, dolu oda.
