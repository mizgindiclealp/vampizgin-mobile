# Vampizgin – Test Raporu ve İzlenebilirlik Matrisi

> Kaynak: `docs/02-functional-requirements.md`, `docs/modules/*.md` (test senaryoları), `docs/06-authentication-authorization.md` §6
> Hazırlayan prompt: `docs/prompts/11-testing.md` (+ 12-game-chat.md) · Kayıt: `docs/prompt-log.md` P-015, P-016
> Tarih: 19.12.2026 · Platform: Android emülatörü (Pixel 8) · Flutter 3.47.5 / Dart 3.13.4

## 1. Test katmanları

| Katman | Konum | Araç | Ne doğrular |
|---|---|---|---|
| Birim (saf Dart) | `test/game_engine/`, `test/*_test.dart` | flutter_test | Oyun motoru (rol dağıtımı, gece, oylama, kazanma, ödül, seviye), doğrulayıcılar, oda kodu, modeller, seed verisi, lobi kuralı, askı süresi |
| Repository | `test/repositories/` | flutter_test + fake_cloud_firestore | Firestore'a yazılan dokümanlar: oda/katılım, oyun başlatma, faz geçişleri, ödül dağıtımı, yönetim ve moderasyon batch'leri, sezon, arkadaşlık |
| Widget | `test/widgets/` | flutter_test | Durum ekranları, kart nadirlik çerçevesi, giriş formu doğrulaması |
| Güvenlik kuralları (backend) | `test_rules/rules.test.mjs` | Firebase Emulator + @firebase/rules-unit-testing | AZ-01 … AZ-12 ve ek yetki senaryoları (28 test) |
| Entegrasyon | `integration_test/app_test.dart` | integration_test (gerçek Firebase) | Uygulama açılışı, oturuma göre yönlendirme, giriş/kayıt ekranları |
| Elle (uçtan uca) | 2 emülatör + test botları | — | Gerçek hesaplarla tam oyun, ödül, sosyal ve yönetim akışları |

**Komutlar**
```powershell
flutter test                                                   # birim + repository + widget
firebase emulators:exec --only firestore "npm --prefix test_rules test"   # güvenlik kuralları
flutter test integration_test -d emulator-5554                 # entegrasyon (emülatör açıkken)
```

## 2. Özet sonuç

| Katman | Test sayısı | Sonuç |
|---|---|---|
| `flutter test` (birim + repository + widget) | 151 | ✅ Tümü geçti |
| Güvenlik kuralları | 28 | ✅ Tümü geçti |
| Entegrasyon | 1 | ✅ Geçti |
| Elle uçtan uca akışlar | 9 | ✅ Geçti |

Durum işaretleri: **✅ Otomatik** = otomatik testle doğrulandı · **🖐 Elle** = emülatörde elle doğrulandı · **◐ Kısmi** · **✖ Uygulanmadı** (gerekçesiyle)

## 3. Elle yapılan uçtan uca akışlar

| # | Akış | Sonuç |
|---|---|---|
| E2E-1 | Kayıt → giriş → oturumun uygulama yeniden açıldığında korunması | ✅ |
| E2E-2 | Admin: başlangıç verisi yükleme (13 kart, 11 rol, 5 sistem rolü) | ✅ |
| E2E-3 | Oda kur → 6 bot ekle → oyunu başlat → gece/sabah/gündüz/oylama → köy kazandı | ✅ |
| E2E-4 | MVP oylaması → ödül dağıtımı → kart açma animasyonu → albümde kart → oda yeniden açıldı | ✅ |
| E2E-5 | İki emülatör: biri anlatıcı, biri oyuncu; gizli rol, gazete, oylama | ✅ |
| E2E-6 | Arkadaş arama → istek → bildirim rozeti → kabul; profil, liderlik, tema değişimi | ✅ |
| E2E-7 | Yönetim: kart oluşturma (boş ad hatası), rol değiştirme (menü bağlantıları değişti) | ✅ |
| E2E-8 | Şikâyet → 1 gün askı → oda kuramama + bildirim → askıyı kaldırma | ✅ |
| E2E-9 | Uzaktan oynama: gündüz köy meydanında yazışma, anlatıcıda okunmamış rozeti | ✅ |

## 4. İzlenebilirlik matrisi

### 4.1 Kimlik doğrulama (AUTH)
| FR | Öncelik | Test(ler) | Durum |
|---|---|---|---|
| FR-AUTH-01 Kayıt | M | `validators_test` (email, password, confirm), kural testi "Kayıt: yalnızca player/active", E2E-1 | ✅ Otomatik + 🖐 |
| FR-AUTH-02 Kullanıcı adı kuralı | M | `validators_test` › username geçerli/geçersiz | ✅ Otomatik |
| FR-AUTH-03 Giriş | M | `widgets_test` › Giriş ekranı (2 test), `integration_test`, E2E-1 | ✅ Otomatik + 🖐 |
| FR-AUTH-04 Çıkış | M | E2E-1 (Ayarlar → Çıkış yap, yan menü) | 🖐 Elle |
| FR-AUTH-05 Oturum korunur | M | `integration_test` (oturum varsa ana sayfa), E2E-1 | ✅ Otomatik + 🖐 |
| FR-AUTH-06 Şifre sıfırlama | S | Ekran ve Firebase çağrısı var; e-posta gönderimi elle denenecek | ◐ Kısmi |
| FR-AUTH-07 Varsayılan `player` | M | Kural testi "Kayıt: yalnızca player/active", `seed_data_test` | ✅ Otomatik |
| FR-AUTH-08 Askıdaki kullanıcı | M | `admin_test` › Askı süresi (4), kural AZ-09 ve "Süresi dolan askı", E2E-8 | ✅ Otomatik + 🖐 |

### 4.2 Oda ve lobi (ROOM)
| FR | Öncelik | Test(ler) | Durum |
|---|---|---|---|
| FR-ROOM-01 Oda kurma | M | `room_game_repository_test` › FR-ROOM-01/02, E2E-3 | ✅ Otomatik |
| FR-ROOM-02 6 haneli kod | M | `room_code_test`, `room_game_repository_test` › FR-ROOM-01/02 | ✅ Otomatik |
| FR-ROOM-03 Oda ayarları | M | `models_test` › RoomSettings, E2E-3 | ✅ Otomatik + 🖐 |
| FR-ROOM-04 Kodla katılma | M | `room_game_repository_test` › FR-ROOM-04, E2E-5 | ✅ Otomatik |
| FR-ROOM-05 Canlı üye listesi | M | `room_game_repository_test` › FR-ROOM-05, E2E-5 | ✅ Otomatik + 🖐 |
| FR-ROOM-06 Hazırım | S | `lobby_rules_test` › hazır olmayan oyuncu, E2E-5 | ✅ Otomatik + 🖐 |
| FR-ROOM-07 Oyuncu atma | S | `room_game_repository_test` › FR-ROOM-07 | ✅ Otomatik |
| FR-ROOM-08 En az 5 oyuncu | M | `lobby_rules_test` (5), `room_game_repository_test` › 5'ten az, `engine_test` › geçersiz sayı | ✅ Otomatik |
| FR-ROOM-09 Aynı odayla yeni oyun | S | `room_game_repository_test` › ödüller dağıtılır, oda yeniden açılır | ✅ Otomatik + 🖐 |
| FR-ROOM-10 QR kod | C | — | ✖ Uygulanmadı (C önceliği; kod paylaşımı panoya kopyalama ile) |

### 4.3 Oyun (GAME)
| FR | Öncelik | Test(ler) | Durum |
|---|---|---|---|
| FR-GAME-01 Rastgele rol, yalnız kendi rolü | M | `engine_test` › T-GE-01/02, `room_game_repository_test` › startGame, kural AZ-03 | ✅ Otomatik |
| FR-GAME-02 Vampirler birbirini görür | M | `engine_test` › FR-GAME-02, `room_game_repository_test` (müttefik yok) | ✅ Otomatik |
| FR-GAME-03 Gece aksiyonu | M | `engine_test` › Gece çözümleme, kural AZ-05 | ✅ Otomatik |
| FR-GAME-04 Gece çözümleme | M | `engine_test` › T-GE-03 … 07, 13, 20–24 | ✅ Otomatik |
| FR-GAME-05 Mizgin duyurusu | M | `engine_test` › T-GE-14, E2E-3 | ✅ Otomatik + 🖐 |
| FR-GAME-06 Geri sayım | M | E2E-3 (PhaseCountdown) | 🖐 Elle |
| FR-GAME-07 Oylama | M | `engine_test` › T-GE-08, 09, pas, ölünün oyu | ✅ Otomatik |
| FR-GAME-08 Ölüler oy/aksiyon gönderemez | M | `engine_test` › ölü oyuncunun aksiyonu, kural AZ-04 | ✅ Otomatik |
| FR-GAME-09 Kazanma kontrolü | M | `engine_test` › T-GE-10 … 12, 15–19 | ✅ Otomatik |
| FR-GAME-10 Vampir sohbeti | S | `chat_rules_test` › vampir yalnızca gece; kural AZ-06, E2E-5 | ✅ Otomatik + 🖐 |
| FR-GAME-11 Genel sohbet | S | `chat_rules_test` › köy meydanı; kural "Köy meydanı: canlı yazar…"; E2E-9 | ✅ Otomatik + 🖐 |
| FR-GAME-12 Duraklat / iptal | S | `room_game_repository_test` (setPaused API), E2E-3 | 🖐 Elle |
| FR-GAME-13 Olay günlüğü | M | `room_game_repository_test` › game_started olayı, `reward_summary_test` | ✅ Otomatik |
| FR-GAME-14 Köy Delisi | M | `engine_test` › T-GE-15 … 19, `reward_test` › T-CR-09 | ✅ Otomatik |
| FR-GAME-15 Haberci | M | `engine_test` › T-GE-22 … 24, kural AZ-05b | ✅ Otomatik |
| FR-GAME-16 Vampir Lordu köy görünür | M | `engine_test` › T-GE-20, 21, 25 | ✅ Otomatik |
| FR-GAME-17 Ölüler sohbeti | C | `chat_rules_test` › ölüler; kural "Ölüler mezarlığı…" | ✅ Otomatik |

### 4.4 Ödül ve kartlar (REWARD, CARD)
| FR | Öncelik | Test(ler) | Durum |
|---|---|---|---|
| FR-REWARD-01 Roller ve kazanan gösterilir | M | `room_game_repository_test` › ödül dağıtımı (oyun finished), E2E-4 | ✅ Otomatik + 🖐 |
| FR-REWARD-02 MVP oylaması | M | `engine_test` › MVP, `reward_test` › T-CR-03, E2E-4 | ✅ Otomatik |
| FR-REWARD-03 XP, seviye, unvan | M | `reward_test` › T-CR-07, XP hesabı; `room_game_repository_test` (xp > 0) | ✅ Otomatik |
| FR-REWARD-04 Kartlar `awardRule`'a göre | M | `reward_test` › T-CR-01 … 11; `room_game_repository_test` (katılım + köy zaferi kartı) | ✅ Otomatik |
| FR-REWARD-05 Kart açma animasyonu | S | E2E-4 (FlipCard) | 🖐 Elle |
| FR-REWARD-06 İstatistikler | M | `room_game_repository_test` › gamesPlayed, wins | ✅ Otomatik |
| FR-REWARD-07 Başarımlar | S | `reward_summary_test` › Başarımlar (2) | ✅ Otomatik |
| FR-CARD-01 Albüm | M | `widgets_test` › Kart görünümü, `admin_social_repository_test` › T-AD-02, E2E-4 | ✅ Otomatik + 🖐 |
| FR-CARD-02 Kilitli kart silüeti | M | E2E-4 | 🖐 Elle |
| FR-CARD-03 Set / nadirlik filtresi | M | E2E-4 | 🖐 Elle |
| FR-CARD-04 Kart detayı | M | E2E-4 | 🖐 Elle |
| FR-CARD-05 Vitrin kartı | C | E2E-6 (profilde vitrin) | 🖐 Elle |

### 4.5 Sosyal ve bildirim (SOCIAL, NOTIF)
| FR | Öncelik | Test(ler) | Durum |
|---|---|---|---|
| FR-SOCIAL-01 Profil düzenleme | M | `models_test` › AppUser, E2E-6 | 🖐 Elle |
| FR-SOCIAL-02 Profil istatistikleri | M | `models_test` › UserStats, E2E-6 | 🖐 Elle |
| FR-SOCIAL-03 Oyun geçmişi | M | E2E-6 | 🖐 Elle |
| FR-SOCIAL-04 Liderlik tablosu | M | `admin_social_repository_test` › sezon (seasonXp sıralaması), E2E-6 | ✅ Otomatik + 🖐 |
| FR-SOCIAL-05 Arkadaş arama / istek | S | `admin_social_repository_test` › FR-SOCIAL-05/06, kural "Arkadaşlık" | ✅ Otomatik |
| FR-SOCIAL-06 Kabul / ret | S | aynı test | ✅ Otomatik |
| FR-SOCIAL-07 Şikâyet | M | `admin_social_repository_test` › Şikâyet açılır…, E2E-8 | ✅ Otomatik + 🖐 |
| FR-NOTIF-01 Bildirim listesi | M | Repository testlerinde bildirim dokümanları (ödül, moderasyon, arkadaşlık, rol), E2E-6 | ✅ Otomatik + 🖐 |
| FR-NOTIF-02 Okundu işaretleme | M | Kural (yalnızca `isRead` güncellenir), E2E-6 | 🖐 Elle |
| FR-NOTIF-03 Okunmamış rozeti | S | E2E-6 | 🖐 Elle |
| FR-NOTIF-04 Odaya davet | C | E2E-6 | 🖐 Elle |

### 4.6 Yönetim (ADMIN)
| FR | Rol | Test(ler) | Durum |
|---|---|---|---|
| FR-ADMIN-01 Kullanıcı listesi | admin | E2E-7 | 🖐 Elle |
| FR-ADMIN-02 Rol değiştirme | admin | `admin_social_repository_test` › T-AD-04, kural "Rol değiştirme", E2E-7 | ✅ Otomatik + 🖐 |
| FR-ADMIN-03 Rol–yetki matrisi | admin | `admin_social_repository_test` › T-AD-06 | ✅ Otomatik |
| FR-ADMIN-04 Kart CRUD | designer | `admin_social_repository_test` › T-AD-01, T-AD-02; kural AZ-01, AZ-07; E2E-7 | ✅ Otomatik + 🖐 |
| FR-ADMIN-05 Kart seti | designer | S29 Setler sekmesi | 🖐 Elle |
| FR-ADMIN-06 Karakter rolü | designer | `admin_social_repository_test` › temel roller; `admin_test` › rol kimliği | ✅ Otomatik |
| FR-ADMIN-07 Başarım yönetimi | designer | — | ✖ Uygulanmadı (başarımlar seed verisiyle tanımlı; yönetim ekranı sonraki sürüme bırakıldı) |
| FR-ADMIN-08 Şikâyet yönetimi | moderator | `admin_social_repository_test` › Şikâyet açılır, üstlenilir… | ✅ Otomatik |
| FR-ADMIN-09 Uyar / askı / kaldır | moderator | `admin_social_repository_test` › T-AD-05, reddedilen şikâyet; kural AZ-08, AZ-12, "Moderatör şikâyeti tek batch…"; E2E-8 | ✅ Otomatik + 🖐 |
| FR-ADMIN-10 İstatistik ekranı | admin | E2E-7 (T-AD-08: oyun yokken EmptyView) | 🖐 Elle |
| FR-ADMIN-11 Sezon | admin | `admin_social_repository_test` › FR-ADMIN-11, kural "Sezon bitişi" | ✅ Otomatik |

### 4.7 Ayarlar (SET)
| FR | Öncelik | Test(ler) | Durum |
|---|---|---|---|
| FR-SET-01 Tema | S | `models_test` › UserSettings, E2E-6 | ✅ Otomatik + 🖐 |
| FR-SET-02 Ses | S | Ayar kaydediliyor; uygulamada ses efekti dosyası yok | ◐ Kısmi |
| FR-SET-03 Titreşim | C | Ayar kaydediliyor; titreşim çağrısı yok | ◐ Kısmi |
| FR-SET-04 Şifre değiştirme | S | Yeniden kimlik doğrulama + güncelleme (S25) | 🖐 Elle |
| FR-SET-05 Hesap silme talebi | C | — | ✖ Uygulanmadı (C önceliği) |

### 4.8 Yetkilendirme senaryoları (docs/06 §6)
AZ-01 … AZ-12 kural testlerinin tamamı `test_rules/rules.test.mjs` içinde, adlarıyla birlikte yer alır (bkz. §2).

## 5. Kabul kriteri kontrolü
- 02-functional-requirements'taki **tüm "M" gereksinimlerinin** bu raporda en az bir otomatik testi ya da elle doğrulanmış akışı vardır.
- Uygulanmayan gereksinimler (FR-ROOM-10, FR-SET-05) yalnızca **C** önceliklidir ya da öncelik sütunu olmayan yönetim maddesidir (FR-ADMIN-07); gerekçeleri yukarıda yazılıdır.

## 6. Bilinen sınırlamalar
- Oyun mantığı Spark planı nedeniyle Cloud Functions yerine anlatıcının cihazında çalışır; hile riskini Security Rules sınırlar (yalnızca anlatıcı faz değiştirir, ödül yalnızca bitmiş oyunda yazılır).
- Entegrasyon testi gerçek Firebase'e bağlanır; tam oyun akışı (kayıt → oyun → albüm) birden çok cihaz/hesap gerektirdiği için elle doğrulanmıştır (§3).
