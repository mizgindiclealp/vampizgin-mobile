# 🧛 Vampizgin

> *Gece düştü. Mizgin geldi.*

**Vampizgin**, arkadaş gruplarının **Vampir Köylü** oyununu telefondan oynayabildiği; gizli rol dağıtımı, gece/gündüz turları ve oylamaların online yönetildiği, oyun sonunda oyunculara **özel tasarlanmış koleksiyon kartlarının** ödül olarak verildiği çok rollü bir Flutter + Firebase mobil oyun uygulamasıdır.

Proje, Mobil Yazılım Geliştirme dersi kapsamında **PDD (Prompt Driven Development)** yaklaşımıyla geliştirilmiştir.

## ✨ Klasik oyundan farkı
- 🃏 **Ödül kartları:** "Gecenin En Sinsi Vampiri", "Kurtarıcı Doktor" gibi 13 özel tasarım kart (4 nadirlik)
- 📖 **Kart albümü** ve set tamamlama
- 🗳️ **MVP oylaması**
- 📜 **Mizgin haberleri:** hikâyeleştirilmiş sabah duyuruları
- 🌍 **Uzaktan oynanabilir:** 💬 köy meydanı sohbeti, 🦇 vampir fısıltısı, 👻 ölüler mezarlığı
- 🍷 **Özgün roller:** Sarhoş Köylü, Mezar Kazıcı, Muhtar, Haberci, Vampir Lordu, Köy Delisi
- 🏆 **Seviye, unvan, sezon ve liderlik tablosu**

## 🧱 Teknolojiler
Flutter · Dart · Firebase Authentication · Cloud Firestore · Security Rules · Riverpod · go_router

## 📊 Ders gereksinimleri
| Gereksinim | Karşılık |
|-----------|----------|
| ≥ 15 tablo / koleksiyon | **25** Firestore koleksiyonu |
| ≥ 15 ekran | **32** ekran |
| Online backend | Firebase |
| Authentication + Authorization | Firebase Auth + Firestore Security Rules |
| Çoklu rol | Admin, Kart Tasarımcısı, Moderatör, Oyuncu, İzleyici (+ oyun içi Anlatıcı) |
| Platform | Android |

## 📱 Ekranlar
| Bölüm | Ekranlar |
|---|---|
| Giriş | S01 Splash · S02 Giriş · S03 Kayıt · S04 Şifremi Unuttum |
| Oyun | S05 Ana Sayfa · S06 Oda Kur · S07 Odaya Katıl · S08 Lobi · S09 Rol Gösterimi · S10–S12 Gece/Sabah/Gündüz · S13 Anlatıcı Paneli · S14 Oyun Sonu & MVP · S15 Kart Ödülü |
| Kartlar | S16 Albüm · S17 Kart Detayı |
| Sosyal | S18 Profil · S19 Profil Düzenle · S20–S21 Oyun Geçmişi · S22 Liderlik · S23 Arkadaşlar · S24 Bildirimler · S25 Ayarlar · S26 Nasıl Oynanır |
| Yönetim | S27 Panel & Sezon · S28 Kullanıcılar & Rol Matrisi · S29 Kartlar & Setler · S30 Kart Formu · S31 Karakter Rolleri · S32 Şikâyetler |

### Ekran görüntüleri
| Giriş | Kart Albümü | Anlatıcı · Gece | Mizgin Gazetesi | Kart Düzenleme (Yönetim) |
|:---:|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/login.png" width="170"> | <img src="docs/screenshots/album.png" width="170"> | <img src="docs/screenshots/narrator-night.png" width="170"> | <img src="docs/screenshots/narrator-newspaper.png" width="170"> | <img src="docs/screenshots/card-editor.png" width="170"> |
| Koyu "gece" teması | Kazanılan kartlar görselli, diğerleri kilitli silüet | Gizli roller, botlar, gece aksiyonları | Sabah duyurusu: anlatıcı köye okur | Canlı kart önizlemesi, nadirlik ve düşme şansı |

## 🔐 Roller ve yetkilendirme
| Rol | Yapabildikleri |
|---|---|
| **Admin** | Her şey; rol–yetki matrisi, sezon, başlangıç verisi |
| **Kart Tasarımcısı** | Kart, set ve karakter rolü yönetimi + oyuncu yetkileri |
| **Moderatör** | Şikâyetler, uyarı/askı + oyuncu yetkileri |
| **Oyuncu** | Oda kurma/katılma, oyun, kartlar, sosyal |
| **İzleyici** | Yalnızca kartları görüntüleme |

Yetkiler Firestore'daki `roles` koleksiyonundan okunur. Arayüz yalnızca yetkili bağlantıları gösterir, asıl koruma ise **`firestore.rules`** içinde backend tarafındadır (26 otomatik kural testi). Oyun içinde ayrıca **Anlatıcı** rolü vardır: odayı kuran kişi.

## 🚀 Kurulum
1. **Gereksinimler:** Flutter 3.47+, Android Studio (SDK + emülatör), Node.js 20+, Firebase CLI (`npm i -g firebase-tools`), JDK 21+ (kural testleri için)
2. Bağımlılıklar:
   ```bash
   flutter pub get
   ```
3. Firebase: proje `vampizgin` (Firestore + E-posta/Şifre Authentication). Kendi projenizle çalıştırmak için `lib/firebase_options.dart` dosyasını kendi değerlerinizle değiştirin, sonra kuralları ve indeksleri yükleyin:
   ```bash
   firebase deploy --only firestore --project <proje-id>
   ```
4. Çalıştır:
   ```bash
   flutter run
   ```
5. İlk admin: kayıt olun, Firebase konsolunda `users/{uid}.role` alanını `admin` yapın. Ardından ☰ → **Yönetim Paneli → Başlangıç verisini yükle** (roller, 13 kart, 11 karakter rolü, sezon).

**Hazır APK:** [Releases](../../releases) sayfasında (`app-release.apk`).

## 🧪 Testler
```bash
flutter test                                                          # birim + repository + widget
firebase emulators:exec --only firestore "npm --prefix test_rules test"  # güvenlik kuralları
flutter test integration_test -d <cihaz>                              # entegrasyon (emülatör açıkken)
```
İzlenebilirlik matrisi ve sonuçlar: [`docs/test-report.md`](docs/test-report.md)

## 📁 PDD Dokümantasyonu
```
docs/
├── 01-project-overview.md            Proje özeti, kapsam, roller
├── 02-functional-requirements.md     Kimlikli gereksinimler (FR-XXX-NN)
├── 03-technical-architecture.md      Mimari, klasör yapısı, kodlama standartları
├── 04-database-design.md             25 koleksiyon, alanlar, ilişkiler, indeksler
├── 05-ui-ux-guidelines.md            Tema, UX kuralları, 32 ekran, navigasyon
├── 06-authentication-authorization.md Roller, yetki matrisi, backend kuralları
├── 07-game-rules.md                  Oyun kuralları, roller, ödül kartı koşulları
├── modules/                          Modül bazlı detaylı gereksinimler
│   ├── auth.md  room-lobby.md  game-engine.md
│   └── card-rewards.md  social.md  admin.md
├── prompts/                          Yapay zekâya verilen sıralı prompt'lar (00–12)
├── prompt-log.md                     Verilen her prompt'un kaydı (P-001 … P-016)
└── test-report.md                    Test raporu ve FR izlenebilirlik matrisi
firestore.rules                       Backend yetkilendirme kuralları
test_rules/                           Kural testleri (Firebase Emulator)
```

### Nasıl geliştirildi?
Her özellik önce dokümante edildi, sonra `docs/prompts/` altındaki sıralı prompt'larla yapay zekâya ürettirildi. Her prompt'un girdisi, üretilen dosyalar, inceleme kararları, test sonucu ve commit'i `docs/prompt-log.md` dosyasına işlendi. Kullanım: [`docs/prompts/00-how-to-use.md`](docs/prompts/00-how-to-use.md)

## 👩‍💻 Geliştirici
**Mizgin Dicle Alp** · 02230224055
