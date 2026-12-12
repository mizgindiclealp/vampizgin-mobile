# 🧛 Vampizgin

> *Gece düştü. Mizgin geldi.*

**Vampizgin**, arkadaş gruplarının **Vampir Köylü** oyununu telefondan oynayabildiği; gizli rol dağıtımı, gece/gündüz turları ve oylamaların online yönetildiği, oyun sonunda oyunculara **özel tasarlanmış koleksiyon kartlarının** ödül olarak verildiği çok rollü bir Flutter + Firebase mobil oyun uygulamasıdır.

Proje, Mobil Yazılım Geliştirme dersi kapsamında **PDD (Prompt Driven Development)** yaklaşımıyla geliştirilmektedir.

## ✨ Klasik oyundan farkı
- 🃏 **Ödül kartları:** "Gecenin En Sinsi Vampiri", "Kurtarıcı Doktor" gibi kendi tasarladığım kartlar
- 📖 **Kart albümü** ve set tamamlama
- 🗳️ **MVP oylaması**
- 📜 **Mizgin haberleri:** hikâyeleştirilmiş sabah duyuruları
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
| Platform | Android (iOS hedefleniyor) |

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
├── prompts/                          Yapay zekâya verilecek sıralı prompt'lar (00–11)
└── prompt-log.md                     Verilen prompt'ların kaydı
firestore.rules                       Backend yetkilendirme kuralları (taslak)
```

Geliştirme sırası için: [`docs/prompts/00-how-to-use.md`](docs/prompts/00-how-to-use.md)

## 👩‍💻 Geliştirici
**Mizgin Dicle Alp** · 02230224055
