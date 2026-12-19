# 03 – Teknik Mimari

> Bu doküman kod üretiminde **uyulması zorunlu** mimari kuralları tanımlar. Yapay zekâ bu kuralların dışına çıkan bir öneri yaparsa önce bu doküman güncellenmeli, sonra kod değiştirilmelidir.

## 1. Genel Mimari

```
┌────────────────────────────────────────────┐
│               Flutter Uygulaması            │
│                                            │
│  screens / widgets   (UI – Presentation)   │
│          │                                 │
│  providers           (Riverpod – State)    │
│          │                                 │
│  repositories        (Veri erişim soyutlama)│
│          │                                 │
│  services            (Firebase SDK sarmalayıcı)│
│                                            │
│  game_engine         (Saf Dart oyun kuralları)│
└───────────────┬────────────────────────────┘
                │ HTTPS / gRPC (TLS)
┌───────────────▼────────────────────────────┐
│                  Firebase                   │
│  Authentication  │  Cloud Firestore         │
│                  │  Security Rules          │
└────────────────────────────────────────────┘
```

### Neden Cloud Functions yok?
- Firebase'in ücretsiz **Spark** planında Cloud Functions kullanılamaz.
- Vampir Köylü'nün doğasında zaten bir **anlatıcı** vardır ve anlatıcı oynamaz, tüm rolleri bilir. Bu nedenle oyun mantığı (rol dağıtımı, gece çözümleme, oy sayımı, ödül dağıtımı) **anlatıcının cihazında** çalışır.
- Güvenlik, **Firestore Security Rules** ile sağlanır: yalnızca anlatıcı oyun durumunu değiştirebilir, oyuncular yalnızca kendi aksiyon/oylarını yazabilir, gizli roller yalnızca sahibine ve anlatıcıya okunur.
- İleride Blaze planına geçilirse, `game_engine` saf Dart olduğu için mantık kolayca sunucuya taşınabilir.

## 2. Teknoloji ve Paketler

| Amaç | Paket | Not |
|------|-------|-----|
| Firebase çekirdek | `firebase_core` | |
| Kimlik doğrulama | `firebase_auth` | |
| Veritabanı | `cloud_firestore` | |
| State yönetimi | `flutter_riverpod`, `riverpod_annotation` | Kod üretimi opsiyonel |
| Navigasyon | `go_router` | Rol bazlı yönlendirme (redirect) |
| Modeller | `freezed`, `json_serializable` | Değişmez modeller |
| Yerel ayarlar | `shared_preferences` | Tema, ses ayarları |
| Animasyon | `flutter_animate` | Kart açma, faz geçişleri |
| Grafik | `fl_chart` | Profil ve yönetim istatistikleri |
| Font | `google_fonts` | Cinzel, Inter. **Sürüm < 9.0.0** (9.x `material_ui` paketine geçti, Flutter 3.47 ile uyumsuz) |
| QR | `qr_flutter` | Oda kodu QR (opsiyonel) |
| Ses | `audioplayers` | Gece/sabah efektleri (opsiyonel) |
| Test | `flutter_test`, `mocktail`, `fake_cloud_firestore` | |

> Kart görselleri **Flutter asset** olarak uygulamaya gömülür (`assets/cards/`). Firebase Storage kullanılmaz (yeni projelerde Blaze planı gerektirir). Kart dokümanı `imageAsset` alanında asset yolunu tutar.

## 3. Klasör Yapısı

```
lib/
├── main.dart
├── app.dart                    # MaterialApp.router, tema
├── firebase_options.dart       # flutterfire configure çıktısı
│
├── core/
│   ├── constants/              # renkler, metinler, koleksiyon adları
│   ├── theme/                  # AppTheme (koyu/açık)
│   ├── router/                 # go_router tanımları ve guard'lar
│   ├── errors/                 # AppException, Failure tipleri
│   ├── utils/                  # validators, formatters, extensions
│   └── permissions/            # Permission enum, PermissionChecker
│
├── models/                     # freezed modeller (04-database-design ile birebir)
├── services/                   # FirebaseAuthService, FirestoreService
├── repositories/               # UserRepository, RoomRepository, GameRepository ...
├── providers/                  # Riverpod provider'ları
├── game_engine/                # SAF DART – Flutter/Firebase import YASAK
│   ├── role_distributor.dart
│   ├── night_resolver.dart
│   ├── vote_resolver.dart
│   ├── win_checker.dart
│   ├── reward_calculator.dart
│   └── mizgin_narrator.dart    # duyuru şablonları
│
├── screens/                    # her ekran kendi klasöründe
│   ├── auth/  home/  room/  game/  cards/  profile/
│   ├── social/  notifications/  settings/  admin/
│
└── widgets/                    # paylaşılan widget'lar
    ├── state_views/            # LoadingView, ErrorView, EmptyView
    ├── cards/                  # CardTile, CardFlip
    └── common/

test/
├── game_engine/                # birim testleri (zorunlu)
├── repositories/               # fake_cloud_firestore ile
└── widgets/                    # widget testleri

assets/
├── cards/                      # kart görselleri
├── roles/                      # karakter rolü görselleri
└── sounds/
```

## 4. Kodlama Standartları

1. **Katman kuralı:** `screens` → `providers` → `repositories` → `services`. Ekranlar Firebase SDK'yı **doğrudan çağıramaz**.
2. **game_engine saf Dart'tır:** `package:flutter` veya `package:cloud_firestore` import edemez. Girdi/çıktı düz modellerdir; böylece birim testi kolaydır.
3. **Modeller:** Her Firestore koleksiyonu için bir `freezed` model; `fromJson/toJson`, `Timestamp` dönüştürücü.
4. **Koleksiyon adları** yalnızca `core/constants/collections.dart` içinde sabit olarak tanımlanır. Kodda string olarak yazılmaz.
5. **Hata yönetimi:** Repository'ler Firebase hatalarını `AppException`'a çevirir. UI'da kullanıcıya Türkçe, anlaşılır mesaj gösterilir.
6. **Asenkron durum:** Riverpod `AsyncValue` kullanılır; her ekranda `.when(data, loading, error)` ile üç durum ele alınır. Liste boşsa `EmptyView` gösterilir.
7. **İsimlendirme:** Dosyalar `snake_case`, sınıflar `PascalCase`, değişkenler `camelCase`. Ekran sınıfları `XxxScreen`, provider'lar `xxxProvider`.
8. **Metinler:** Kullanıcıya görünen metinler `core/constants/strings.dart` içinde (ileride i18n'e geçiş için).
9. **Lint:** `flutter_lints` aktif; uyarısız derleme hedeflenir.
10. **Yorumlar:** Bir gereksinimi karşılayan fonksiyonun üstüne ilgili kimlik yazılır: `// FR-GAME-04`.
11. **Yapay zekâ kuralı:** Üretilen kod incelenmeden commit edilmez. Commit mesajı ilgili prompt dosyasını referans verir: `feat(game): gece çözümleme (prompts/05-game-engine.md)`.

## 5. Gerçek Zamanlı Veri Akışı

- Lobi, oyun durumu, oyuncu listesi, Mizgin duyuruları ve sohbet **Firestore snapshot dinleyicileri** (`StreamProvider`) ile izlenir.
- Faz geçişleri anlatıcı tarafından tek bir **batch write / transaction** ile yapılır (oyun dokümanı + olay kaydı + gerekirse oyuncu durumları birlikte).
- Faz zamanlayıcıları: `games/{id}.phaseEndsAt` alanına sunucu zamanı yazılır; istemciler kalan süreyi buna göre hesaplar.

## 6. Ortamlar

| Ortam | Açıklama |
|-------|----------|
| `dev` | Firebase Emulator Suite (Auth + Firestore) – yerel geliştirme ve kural testleri |
| `prod` | Gerçek Firebase projesi `vampizgin` |

## 7. Platform

- **Android:** birincil hedef, minSdk 23. Emülatör ve gerçek cihazda test edilir.
- **iOS:** Flutter sayesinde destek hedeflenir, Mac erişimi olursa test edilir.
- Dikey (portrait) kilitli yönlendirme.

## 8. Güvenlik

- Tüm trafik Firebase SDK üzerinden TLS ile şifrelidir.
- Şifreler yalnızca Firebase Auth tarafından tutulur; Firestore'da şifre veya hassas kimlik bilgisi saklanmaz.
- `firebase_options.dart` istemci yapılandırmasıdır ve gizli değildir; erişim kontrolü Security Rules ile yapılır.
- Ayrıntı: `06-authentication-authorization.md`
