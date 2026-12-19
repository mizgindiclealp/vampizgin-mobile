# Prompt Kayıt Defteri (Prompt Log)

> Yapay zekâya verilen **her** prompt buraya kaydedilir: hangi aşamada, hangi doküman bağlamıyla, ne üretildi, ne düzeltildi. Böylece gereksinim → prompt → kod → test zinciri izlenebilir.

## Kayıt Şablonu

```
### P-XXX · <tarih> · <prompt dosyası>
- **Araç / model:** (ör. Claude, ChatGPT, Copilot)
- **Bağlam olarak verilen dokümanlar:**
- **Amaç:**
- **Üretilen / değişen dosyalar:**
- **İnceleme notları:** (hatalar, beklenmeyen değişiklikler, elle düzeltmeler)
- **Takip prompt'ları:** (düzeltme için verilen ek prompt'lar ve özetleri)
- **Doküman güncellemesi:** (varsa hangi doküman, neden)
- **Test sonucu:** (flutter analyze / flutter test / elle test)
- **Commit:**
```

---

## Kayıtlar

### P-001 · 2026-12-09 · (planlama)
- **Araç / model:** Claude
- **Amaç:** Proje konusunun belirlenmesi, sınıf listesindeki projelerden farklı bir fikir seçilmesi.
- **Sonuç:** "Vampir Köylü + ödül kartları" fikri seçildi, adı **Vampizgin** oldu. GitHub reposu açıldı, proje listesi dolduruldu.

### P-002 · 2026-12-12 · (dokümantasyon)
- **Araç / model:** Claude
- **Amaç:** PDD dokümanlarının ilk sürümünün hazırlanması.
- **Üretilen dosyalar:** `docs/01` … `docs/07`, `docs/modules/*`, `docs/prompts/*`, `firestore.rules` (taslak), `README.md`.
- **İnceleme notları:** Oyun kuralları, roller ve kart listesi Mizgin tarafından gözden geçirilecek.
- **Doküman güncellemesi:** —
- **Commit:** `docs: PDD dokümanlarının ilk sürümü`

### P-003 · 2026-12-12 · (dokümantasyon – yeni roller)
- **Araç / model:** Claude
- **Amaç:** Üç yeni karakter rolünün eklenmesi: **Köy Delisi** (tarafsız, oylamayla elenirse tek başına kazanır), **Haberci** (bir kez Mizgin gazetesine anonim ihbar yazar), **Vampir Lordu** (Gözcüye köylü görünür).
- **Değişen dosyalar:** `07-game-rules.md` (roller, dağılım, gece çözümleme, kazanma sırası, 3 yeni kart, kenar durumları), `04-database-design.md` (`neutral` takımı, `appearsAsTeam`, `winCondition`, `actionUses`, `herald_note`, `text`), `02-functional-requirements.md` (FR-GAME-14…16), `modules/game-engine.md` (T-GE-15…25), `modules/card-rewards.md` (T-CR-09…11), `modules/admin.md`, `prompts/02`, `prompts/05`, `prompts/07`, `firestore.rules`, `01-project-overview.md`, `README.md`.
- **Karar:** "Kanlı Ay" şans kartı (%3) olduğu gibi kalacak.
- **Commit:** `docs: Köy Delisi, Haberci ve Vampir Lordu rolleri eklendi`

### P-004 · 2026-12-18 · (ortam kurulumu)
- **Araç / model:** Claude
- **Amaç:** Geliştirme ortamının kurulması ve Firebase bağlantısının doğrulanması.
- **Yapılanlar:**
  - `flutter create --org com.mizgin --project-name vampizgin --platforms android,ios .`
  - Kullanıcı adındaki "İ" karakteri nedeniyle emülatör açılmıyordu → Android SDK `C:\Android\Sdk`, AVD `C:\Android\avd`, `PUB_CACHE=C:\pub-cache`, `GRADLE_USER_HOME=C:\gradle-home` olarak taşındı.
  - NDK 28.2.13676358 Android Studio SDK Manager ile kuruldu.
  - Firebase projesi `vampizgin` oluşturuldu; Authentication (E-posta/Şifre) ve Firestore (eur3, production mode) açıldı.
  - `flutterfire configure` yeni projeyi listeleyemediği için uygulamalar `firebase apps:create` ile kaydedildi, `lib/firebase_options.dart` `firebase apps:sdkconfig` çıktısından elle yazıldı.
  - `lib/main.dart` geçici bağlantı testi: Firestore sunucusuna ulaşıldı (permission-denied = beklenen).
- **Doküman güncellemesi:** —
- **Commit:** `chore: Flutter projesi oluşturuldu ve Firebase bağlantısı kuruldu`

### P-005 · 2026-12-19 · prompts/01-project-setup.md
- **Araç / model:** Claude
- **Bağlam olarak verilen dokümanlar:** 01-project-overview, 03-technical-architecture, 05-ui-ux-guidelines (§1–4)
- **Amaç:** Proje iskeleti: klasör yapısı, tema, router, ortak durum ekranları, sabitler.
- **Üretilen / değişen dosyalar:** `lib/main.dart`, `lib/app.dart`, `lib/core/theme/{app_colors,app_theme}.dart`, `lib/core/constants/{strings,collections}.dart`, `lib/core/router/{app_routes,app_router}.dart`, `lib/screens/{placeholder_screen,shell/main_shell,dev/dev_screen_index}.dart`, `lib/widgets/state_views/{loading,error,empty}_view.dart`, `pubspec.yaml` (assets, flutter_riverpod, go_router, google_fonts), boş katman klasörleri.
- **İnceleme notları:**
  - `google_fonts` 9.x yeni `material_ui` paketini kullanıyor; Flutter 3.47'deki `TextTheme` ile tür uyuşmazlığı → derleme hatası. Sürüm `">=6.0.0 <9.0.0"` olarak sabitlendi.
  - Windows'ta `flutter pub add "paket:<sürüm"` çalışmıyor (`<` işareti cmd tarafından yönlendirme sanılıyor) → sürüm `pubspec.yaml`'a elle yazıldı.
  - Lint düzeltmeleri: `prefer_initializing_formals` (AppRoute.demoPath), gereksiz `!` kaldırıldı.
  - Prompt'ta olmayan ek: geliştirme amaçlı **Ekran Haritası** (`/dev/screens`) – teslimden önce kaldırılacak.
- **Doküman güncellemesi:** 03-technical-architecture §2'ye google_fonts sürüm notu eklendi.
- **Test sonucu:** `flutter run` başarılı; koyu tema, Cinzel başlıklar, 4 sekmeli alt navigasyon çalışıyor.
- **Commit:** `feat(core): proje iskeleti, tema ve 32 rota (prompts/01-project-setup.md)`

### P-006 · 2026-12-19 · prompts/02-models-and-database.md
- **Araç / model:** Claude
- **Bağlam olarak verilen dokümanlar:** 03-technical-architecture, 04-database-design, 06-authentication-authorization (§2), 07-game-rules (§3, §7, §8)
- **Amaç:** 25 koleksiyonun modelleri, Firestore servis katmanı, repository iskeletleri, hata tipi ve seed verisi.
- **Üretilen / değişen dosyalar:**
  - `tool/gen_models.py` → `lib/models/` (25 model + 2 gömülü tip + 21 enum + barrel), `test/models/models_test.dart`
  - `lib/core/errors/app_exception.dart` (Firebase hata kodları → Türkçe mesaj, `guard()` yardımcı)
  - `lib/services/firestore_service.dart` (25 koleksiyon yolu), `lib/services/seed_service.dart`
  - `lib/repositories/*.dart` – 10 repository arayüzü + Firestore iskeleti (gövdeler `UnimplementedError('FR-…')`)
  - `lib/core/seed/seed_data.dart` – 5 rol, 17 yetki, 11 karakter rolü, 1 set + 13 kart, 6 başarım, 1 sezon, unvanlar
  - `test/seed_data_test.dart`
  - `lib/core/theme/app_colors.dart` – `Rarity.value/fromValue`
- **İnceleme notları / kararlar:**
  - **freezed yerine üretici betik:** google_fonts'taki sürüm uyumsuzluğu tekrar yaşanmasın, build_runner adımı olmasın diye. Doküman (03 §2, §4.3) ve prompts/02 güncellendi.
  - Flutter'daki `Card` widget'ıyla çakışmasın diye kart modeli `GameCard`; motorla karışmasın diye karakter rolü modeli `GameRole`.
  - Seed'in Firestore'a yazılması için admin'in kurallarda `roles` dokümanı olmadan da yetkili olması gerekir (tavuk-yumurta) → Prompt 03'te `isAdmin()` istisnası eklenecek.
- **Doküman güncellemesi:** 03-technical-architecture §2, §4.3; prompts/02-models-and-database.md
- **Test sonucu:** (Mizgin çalıştıracak) `flutter analyze`, `flutter test`
- **Commit:** `feat(data): 25 model, repository iskeletleri ve seed verisi (prompts/02-models-and-database.md)`

### P-007 · 2026-12-19 · prompts/03-security-rules.md
- **Araç / model:** Claude
- **Bağlam olarak verilen dokümanlar:** 04-database-design, 06-authentication-authorization, firestore.rules (taslak), lib/models (P-006 çıktısı)
- **Amaç:** Kuralları tamamlamak, test etmek, Firebase'e yayımlamak.
- **Taslakta bulunan sorunlar ve düzeltmeler:**
  1. Oyun başlatma batch'i reddedilirdi: alt doküman kuralları `get(games/..)` ile henüz var olmayan oyunu okuyordu → `getAfter()` (`isNarratorAfter`).
  2. Tavuk-yumurta: `roles` dokümanları yokken admin bile seed yazamazdı → `hasPerm()` içinde admin istisnası.
  3. `text: null` olan gece aksiyonları reddedilirdi (`null.size()`) → `data.get('text', null) == null || ...`.
  4. Eklenenler: kayıt sırasında `uid` eşleşmesi, oda kapasite kontrolü, anlatıcının üyelerin `isReady` alanını sıfırlaması, Avcı atışı için `morning` fazında aksiyon, ödül yetkisi için `isRewardingNarrator()` yardımcı fonksiyonu.
- **Üretilen / değişen dosyalar:** `firestore.rules`, `firestore.indexes.json`, `firebase.json`, `.firebaserc`, `test_rules/{package.json,rules.test.mjs}`, `.gitignore`
- **Doküman güncellemesi:** 06-authentication-authorization §4 (admin istisnası, getAfter), §6 (test çalıştırma)
- **Test sonucu:** (Mizgin çalıştıracak) emülatörde kural testleri, `firebase deploy --only firestore`
- **Commit:** `feat(security): Firestore kuralları, indeksler ve kural testleri (prompts/03-security-rules.md)`

### P-008 · 2026-12-19 · prompts/04-auth.md
- **Araç / model:** Claude
- **Bağlam olarak verilen dokümanlar:** modules/auth.md, 06-authentication-authorization, 05-ui-ux-guidelines, 03-technical-architecture
- **Amaç:** Kayıt/giriş/çıkış/şifre sıfırlama, oturum yönetimi, rol bazlı rota ve menü koruması.
- **Üretilen / değişen dosyalar:**
  - `lib/repositories/auth_repository.dart` (yeni), `user_repository.dart` (watchUser, getUser, isUsernameTaken), `role_repository.dart` (watchRole)
  - `lib/providers/auth_providers.dart` – authState, currentUser, currentPermissions, hasPermission
  - `lib/core/permissions/app_permission.dart` – 17 yetki enum'u
  - `lib/core/utils/validators.dart` + `test/validators_test.dart`
  - `lib/screens/auth/` – S01 Splash, S02 Giriş, S03 Kayıt (8 emoji avatar), S04 Şifremi Unuttum, ortak `AuthScaffold`
  - `lib/widgets/common/avatar_circle.dart`
  - `lib/core/router/app_router.dart` – `redirect` + `refreshListenable`; rota→yetki tablosu; askı kontrolü; reddedilince SnackBar
  - `lib/screens/shell/main_shell.dart` – yan menü (yetkiye göre yönetim bağlantıları, çıkış), askı uyarı şeridi
  - `lib/screens/dev/dev_screen_index.dart` – admin için "Başlangıç verisini yükle" (geçici; S27'ye taşınacak)
- **İnceleme notları / kararlar:**
  - Kayıt sırası değişti: kullanıcı adı sorgusu kurallar gereği oturum açıldıktan sonra yapılabiliyor (modules/auth.md güncellendi).
  - İstemci yetki mantığı kurallarla aynı: admin her yetkiye sahip, askıdaki kullanıcı hiçbirine.
  - Seed yüklenmeden önce `roles` olmadığı için player'ın yetkisi boş görünür (oda butonları gizli) – backend ile tutarlı.
- **Doküman güncellemesi:** modules/auth.md §4
- **Test sonucu:** `flutter analyze` temiz (1 lint düzeltildi: `use_null_aware_elements`), `flutter test` geçti. Kayıt → ana sayfa çalıştı. Console'dan `role: admin` yapıldı, Ekran Haritası'ndan seed yüklendi; Firestore'da 13 kart, 11 karakter rolü, 5 rol görüldü.
- **Ek not:** P-007 kural testleri ve deploy da başarılı (18/18, emülatör portu 8080 doluydu → 8085).
- **Commit:** `feat(auth): kayıt, giriş, oturum ve rol bazlı yönlendirme (prompts/04-auth.md)`

### P-009 · 2026-12-19 · prompts/05-game-engine-core.md
- **Araç / model:** Claude
- **Bağlam olarak verilen dokümanlar:** 07-game-rules (tamamı), modules/game-engine (§2, §9), modules/card-rewards (§4.1, §8), 03-technical-architecture
- **Amaç:** Oyun kurallarını uygulayan saf Dart motoru + testler (önce test senaryoları, sonra kod).
- **Üretilen dosyalar:** `lib/game_engine/` (9 dosya), `test/game_engine/{fixtures,engine_test,reward_test}.dart`
- **Kapsanan kurallar:** rol dağıtımı (Fisher–Yates, Lord vampir yerine, min. oyuncu filtreleri), doktor koruması (üst üste aynı kişi yok, kendine 1 kez), vampir çoğunluğu + anlatıcı eşitlik kararı, Gözcü/Sarhoş (%50 ters)/Lord (köy görünür), Mezar Kazıcı (yalnız önceden ölmüşler), Haberci (1 hak, öldüğü gece de yayımlanır, 200 karakter), Muhtar ağırlıklı oy, eşitlikte eleme yok, Avcı atışı, Köy Delisi önceliği, kazanma sırası, MVP eşitliği, 13 ödül kuralı, XP ve seviye/unvan, Mizgin şablonları.
- **İnceleme notları / kararlar:**
  - Motor enum adları (`Side`, `ActionKind`, `Winner`) Firestore modelleriyle çakışmasın diye farklı.
  - "Motor saf Dart" kuralı bir testle otomatik denetleniyor (import taraması).
  - Kanlı Ay olasılığı 5000 denemelik istatistik testiyle doğrulandı (~%3).
- **Doküman güncellemesi:** modules/game-engine.md §2.1
- **Test sonucu:** `flutter analyze` temiz, `flutter test test/game_engine` – tüm testler ilk çalıştırmada geçti.
- **Commit:** `feat(engine): saf Dart oyun motoru ve kural testleri (prompts/05-game-engine-core.md)`

### P-010 · 2026-12-19 · prompts/06-room-lobby.md
- **Araç / model:** Claude
- **Bağlam olarak verilen dokümanlar:** modules/room-lobby, 07-game-rules §2, 04-database-design §4.5–4.7, 05-ui-ux-guidelines (S05–S08), 06 §2.4
- **Amaç:** Gerçek ana sayfa, oda kurma, kodla katılma, canlı lobi ve oyunu başlatma.
- **Üretilen / değişen dosyalar:**
  - `lib/repositories/room_repository.dart` (tamamı; katılma/ayrılma transaction ile), `game_repository.dart` (startGame – tek batch, watchGame), `card_repository.dart` (watchGameRoles), `stats_repository.dart` (watchStats), `engine_mappers.dart` (model ↔ motor)
  - `lib/core/utils/room_code.dart` + `test/room_code_test.dart`
  - `lib/providers/room_providers.dart`
  - `lib/screens/home/home_screen.dart` (S05), `lib/screens/room/{create_room,join_room,lobby}_screen.dart` (S06–S08), `room_actions.dart`
  - `lib/core/router/app_router.dart` (gerçek ekranlar)
  - `firestore.rules` + `test_rules/rules.test.mjs` – admin'e özel test botları
- **İnceleme notları / kararlar:**
  - Tek kişiyle test edilebilmesi için admin'e özel **test botları** eklendi (kurallar + testler ile sınırlandırıldı).
  - Oyun başlatma, motorun `RoleDistributor`'ını kullanır; kurallar arayüzde de (`validate`) gösterilir.
  - "Tek odada üyelik" kuralı ertelendi (modules/room-lobby §4.1).
- **Doküman güncellemesi:** 06 §4.1, modules/room-lobby §4.1
- **Test sonucu:** Uygulamada doğrulandı: oda kuruldu, 6 test botu eklendi, oyun başlatıldı; Firestore'da `games/{id}` + `players` + `secrets` + `roleCounts` (1 vampir, 1 doktor, 1 gözcü, 3 köylü) oluştu. Kurallar yayımlandı.
- **Commit:** `feat(room): ana sayfa, oda kurma/katılma, lobi ve test botları (prompts/06-room-lobby.md)`

### P-011 · 2026-12-19 · prompts/07-game-screens.md
- **Araç / model:** Claude
- **Bağlam olarak verilen dokümanlar:** modules/game-engine, 07-game-rules, 05-ui-ux-guidelines (S09–S13, S26), 04-database-design §4.7–4.13, 06 §2.4
- **Amaç:** Oyunun oynanabilir hâle gelmesi: rol kartı, gece, Mizgin sabahı, gündüz, oylama, anlatıcı paneli.
- **Üretilen / değişen dosyalar:**
  - `lib/repositories/game_repository.dart` (izleme ve oyuncu hamleleri), **`narrator_repository.dart`** (faz geçişleri, önizleme/onay, Avcı, iptal, bot hamleleri, `GameSnapshot`)
  - `lib/providers/game_providers.dart`
  - `lib/screens/game/role_reveal_screen.dart` (S09 – basılı tut, 3B dönen kart), `game_screen.dart` (S10–S12 + oyun sonu), `narrator_screen.dart` (S13), `rules_screen.dart` (S26), `widgets/{phase_countdown,player_grid,vampire_chat}.dart`
  - `firestore.rules` – oyuncu kendi aksiyon/oy dokümanını henüz yokken de okuyabilir (kimlikten kontrol); `firestore.indexes.json` – messages(channel, createdAt); `test_rules` +1 test
- **İnceleme notları / kararlar:**
  - Avcı atışı anlatıcı üzerinden (modules/game-engine §4.1).
  - "Oylama çözüldü" ayrı bir faz değil, `vote_result` olayıyla anlaşılır.
  - Gece ekranında aksiyonu olmayan oyuncular "Köy uyuyor" görür; ölüler izleyici modunda.
- **Doküman güncellemesi:** modules/game-engine §4.1
- **Test sonucu:** `flutter analyze` – 2 lint düzeltildi (`avoid_types_as_parameter_names`: Firestore'daki `count` sınıfı; `use_build_context_synchronously`). Kural testleri geçti, kurallar ve indeks yayımlandı. Anlatıcı + 6 test botuyla ilk oyun baştan sona oynandı.
- **Commit:** `feat(game): rol kartı, gece/sabah/gündüz/oylama ve anlatıcı paneli (prompts/07-game-screens.md)`

### P-012 · 2026-12-19 · prompts/08-card-rewards.md
- **Araç / model:** Claude
- **Bağlam olarak verilen dokümanlar:** modules/card-rewards, 07-game-rules §6–8, 04-database-design §4.14–4.20, 05-ui-ux-guidelines (S14–S17)
- **Amaç:** MVP oylaması, ödül dağıtımı, kart açma, albüm ve kart detayı.
- **Ek düzeltme (geri bildirim):** Mizgin gazetesi yalnızca oyuncu ekranında görünüyordu; anlatıcı paneline "📢 Köye oku" bölümü eklendi (`widgets/newspaper.dart` ortaklaştırıldı).
- **Üretilen / değişen dosyalar:**
  - `lib/repositories/narrator_repository.dart` – `distributeRewards`, `botMvpVotes`; `game_repository.dart` – MVP oyu; `card_repository.dart` – katalog/albüm; `user_repository.dart` – vitrin kartı; `engine_mappers.dart`
  - `lib/services/reward_summary.dart` + `test/reward_summary_test.dart`
  - `lib/providers/card_providers.dart`
  - `lib/widgets/cards/game_card_view.dart` (kart ön/arka/kilitli yüz, dönen kart)
  - `lib/screens/rewards/{result,rewards}_screen.dart` (S14, S15), `lib/screens/cards/{album,card_detail}_screen.dart` (S16, S17)
- **İnceleme notları / kararlar:**
  - Kurallar ödül yazımı için `finished` oyunu şart koştuğu için oyun önce ayrı bir yazmayla bitirilir.
  - Başarım XP'si de toplam XP'ye eklenir.
  - Kart görselleri (Mizgin'in tasarımları) eklenene kadar emojili tasarım.
- **Doküman güncellemesi:** modules/card-rewards §4.0
- **Test sonucu:** 2 lint düzeltildi (`sum` adı – Firestore'daki `sum` sınıfı; `use_null_aware_elements`). Botlarla oyun oynandı, MVP oylandı, ödüller dağıtıldı, oda otomatik yeniden açıldı ve lobiye dönüldü.
- **Commit:** `feat(cards): MVP, ödül dağıtımı, kart açma ve albüm (prompts/08-card-rewards.md)`

### P-013 · 2026-12-19 · prompts/09-social.md
- **Araç / model:** Claude
- **Bağlam olarak verilen dokümanlar:** modules/social, 04-database-design (§4.1, 4.20–4.24), 05-ui-ux-guidelines (S18–S25)
- **Amaç:** Profil, sosyal özellikler, bildirimler ve ayarlar.
- **Üretilen / değişen dosyalar:**
  - Repository'ler: `user` (profil, ayarlar, kullanıcı adı arama), `stats` (liderlik, geçmiş, aktif sezon), `social` (arkadaşlık + bildirim), `notification`, `report` (şikâyet), `achievement` (okuma), `auth` (şifre değiştirme)
  - `lib/providers/social_providers.dart`
  - `lib/screens/social/` – S18 profil, S19 profil düzenle, S20 geçmiş + S21 detay + S22 liderlik (`history_screen.dart`), S23 arkadaşlar, S24 bildirimler, S25 ayarlar, şikâyet penceresi
  - `app.dart` (tema ayarı), `home_screen.dart` (okunmamış bildirim rozeti), `app_router.dart`
  - `firestore.rules` (arkadaşlık okuma, `userIds.size() == 2`) + 1 kural testi
- **İnceleme notları / kararlar:** modules/social §4.1
- **Doküman güncellemesi:** modules/social §4.1
- **Test sonucu:** analyze temiz, tüm testler geçti, kural testleri 22/22; deploy edildi, iki emülatörle arkadaşlık ve bildirim akışı denendi.
- **Commit:** `feat(social): profil, geçmiş, liderlik, arkadaşlar, bildirimler, ayarlar (prompts/09-social.md)`

### P-014 · 2026-12-19 · prompts/10-admin.md
- **Araç / model:** Claude
- **Bağlam olarak verilen dokümanlar:** modules/admin, 06-authentication-authorization, 04-database-design (§4.2–4.4, 4.15–4.16, 4.18, 4.21, 4.24–4.25), 07-game-rules (§3, §7)
- **Amaç:** Yönetim panelleri (S27–S32), moderasyon, rol/yetki matrisi, sezon yönetimi.
- **Üretilen / değişen dosyalar:**
  - Repository'ler: `card` (kart/set/karakter rolü kaydetme, yumuşak silme), `role` (matris, rol değiştirme – tek batch), `report` (liste, üstlen, uyar/askı/ret, askı kaldırma – tek batch), `stats` (sistem özeti, son oyunlar, sezonu bitir), `user` (tüm kullanıcılar)
  - `lib/providers/admin_providers.dart`, `lib/core/constants/labels.dart`, `lib/core/utils/user_status.dart`
  - `lib/screens/admin/` – S27 panel + sezon + başlangıç verisi, S28 kullanıcılar + matris, S29 kartlar + setler, S30 kart formu (canlı önizleme), S31 karakter rolleri, S32 şikâyetler, ortak onay diyalogları
  - `app_router.dart` (yönetim rotaları, yer tutucular kaldırıldı), `main_shell.dart`, `album_screen.dart`, `card_providers.dart`, `game_card_view.dart`, `dev_screen_index.dart`
  - `firestore.rules` (askı süresi, rol/moderasyon korumaları, sezon sıfırlama, olay günlüğü) + 4 kural testi; `test/admin_test.dart`
- **İnceleme notları / kararlar:** modules/admin §3.1
- **Doküman güncellemesi:** modules/admin §3.1
- **Hata ve düzeltme:** Başka oyuncunun profilini `context.push('/profile/:uid')` ile açmak sekme kabuğunu ikinci kez yığına ekledi (`keyReservation` assertion). Kabuk dışında yeni rota `/user/:uid` eklendi; arkadaşlar, liderlik ve kullanıcı yönetimi bu rotayı kullanır. Bir `use_build_context_synchronously` uyarısı giderildi.
- **Test sonucu:** analyze temiz, birim testleri ve kural testleri (26) geçti; deploy edildi. İki emülatörde kart oluşturma, rol değiştirme, şikâyet → askı → askı kaldırma akışları denendi.
- **Commit:** `feat(admin): yönetim panelleri, moderasyon, rol matrisi, sezon (prompts/10-admin.md)`

### P-015 · 2026-12-19 · prompts/11-testing.md + teslim hazırlığı
- **Araç / model:** Claude
- **Bağlam olarak verilen dokümanlar:** 02-functional-requirements, modules/*.md (test senaryoları), 06-authentication-authorization §6, mevcut `test/` listesi
- **Amaç:** Eksik testleri tamamlamak, FR izlenebilirlik matrisini çıkarmak, uygulamayı teslime hazırlamak.
- **Üretilen / değişen dosyalar:**
  - `test/repositories/room_game_repository_test.dart` (oda, katılım, oyun başlatma, faz geçişleri, ödül dağıtımı – fake_cloud_firestore)
  - `test/repositories/admin_social_repository_test.dart` (kart, rol, matris, şikâyet/askı, sezon, arkadaşlık)
  - `test/widgets/widgets_test.dart` (durum ekranları, kart nadirlik çerçevesi, giriş doğrulaması), `test/lobby_rules_test.dart`, `test/widget_test.dart`
  - `integration_test/app_test.dart` (açılış ve yönlendirme duman testi)
  - `lib/core/utils/lobby_rules.dart` (lobi "Başlat" kuralı saf fonksiyona çıkarıldı, `lobby_screen.dart` kullanıyor)
  - `docs/test-report.md` (test katmanları, elle E2E akışları, FR matrisi)
  - Teslim: Ekran Haritası (`dev_screen_index.dart`, `devScreens` rotası) kaldırıldı; `AndroidManifest.xml` INTERNET izni (release) ve uygulama adı; `README.md` tamamlandı; kart görselleri (`assets/cards/*.png`, Canva ile üretildi)
  - `pubspec.yaml` – dev: `fake_cloud_firestore`, `integration_test`
- **İnceleme notları / kararlar:** Tam oyun akışı birden çok hesap gerektirdiğinden entegrasyon testi duman testiyle sınırlandı; akış elle doğrulandı (test-report §3). Uygulanmayan C öncelikli maddeler ve FR-ADMIN-07 raporda gerekçeleriyle listelendi.
- **Doküman güncellemesi:** docs/test-report.md (yeni), README.md
- **Test sonucu:** `flutter analyze` temiz; `flutter test` 143 testin tümü, kural testleri 26/26, entegrasyon testi emülatörde geçti; release APK derlendi. Kart görselleri 1024→640 px küçültüldü (19 MB → 7,5 MB).
- **Commit:** `test: repository, widget ve entegrasyon testleri, test raporu (prompts/11-testing.md)` + `chore: teslim – Ekran Haritası kaldırıldı, README, kart görselleri`

### P-016 · 2026-12-19 · prompts/12-game-chat.md
- **Araç / model:** Claude
- **Bağlam olarak verilen dokümanlar:** 02-functional-requirements (FR-GAME-10, 11, 17), 04-database-design (messages), 06 (AZ-06), modules/game-engine §5, `vampire_chat.dart`
- **Amaç:** Oyunun farklı yerlerdeki oyuncularla oynanabilmesi için uygulama içi sohbet (kullanıcı talebi: "oyun sadece yüz yüze mi oynanıyor?").
- **Üretilen / değişen dosyalar:**
  - `lib/core/utils/chat_rules.dart` (kanal okuma/yazma kuralları – saf sınıf)
  - `lib/screens/game/widgets/game_chat.dart` (AppBar kanal düğmeleri + okunmamış rozeti + sohbet penceresi); `vampire_chat.dart` kaldırıldı
  - `game_screen.dart` (FAB yerine AppBar'da sohbet), `narrator_screen.dart` (tüm kanallar salt okunur)
  - `test/chat_rules_test.dart`, `test_rules/rules.test.mjs` (+2 kural testi)
  - Dokümanlar: FR-GAME-11 önceliği C→S, yeni FR-GAME-17; `prompts/12-game-chat.md`, `00-how-to-use.md`, `test-report.md`, `README.md`
- **İnceleme notları / kararlar:** Firestore kuralları public/dead kanallarını baştan destekliyordu; değişiklik yalnızca arayüz ve testler. Sohbet düğmeleri, oylama/aksiyon butonlarını kapatmasın diye FAB yerine AppBar'a taşındı. Anlatıcı tarafsız kalsın diye yalnızca okur.
- **Doküman güncellemesi:** 02 (FR-GAME-11, 17), test-report §4.3, README
- **Hata ve düzeltme:** İlk denemede mesajlar listede görünmedi. Sorgu (`where channel` + `orderBy createdAt` + `limitToLast`) ters sıralı bileşik indeks gerektiriyordu ve hata, alt sayfanın arkasında kalan SnackBar'da kayboluyordu. Sıralama istemciye alındı (indeks gerekmez); gönderme ve yükleme hataları artık sohbet penceresinin içinde gösteriliyor.
- **Test sonucu:** `flutter test` 151/151, kural testleri 28/28; iki emülatörde köy meydanı sohbeti ve anlatıcı rozeti doğrulandı. Sürüm 1.1.0+2.
- **Commit:** `feat(game): köy meydanı ve ölüler sohbeti – uzaktan oynama (prompts/12-game-chat.md)`

