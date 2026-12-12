# 01 – Proje Genel Bakışı

> **Doküman tipi:** PDD temel dokümanı · **Sürüm:** 0.1 · **Durum:** Taslak
> Bu doküman, yapay zekâya verilecek tüm prompt'ların ortak bağlamıdır. Her prompt'un başına bu dosya eklenmelidir.

## 1. Proje Adı

**Vampizgin** – *"Gece düştü. Mizgin geldi."*

İsim, geliştiricinin adı **Mizgin** (Kürtçe: *müjde, haber getiren*) ile oyunun teması **vampir** kelimelerinin birleşiminden oluşur. Oyunda her sabah köye gece olanları duyuran anlatım da **"Mizgin"** olarak adlandırılır.

## 2. Projenin Amacı

Vampizgin, arkadaş gruplarının yüz yüze oynadığı klasik **Vampir Köylü** (Mafya / Werewolf) oyununu telefona taşıyan, online çalışan bir Flutter mobil oyun uygulamasıdır.

Uygulama:
- Gizli rolleri otomatik ve adil şekilde dağıtır,
- Gece / gündüz turlarını, gece aksiyonlarını ve oylamaları online yönetir,
- Anlatıcıya (oyun yöneticisi) tüm oyunu tek ekrandan yönetebileceği bir panel sunar,
- Oyun sonunda oyunculara **özel tasarlanmış koleksiyon kartları** ödül olarak verir,
- Oyuncuların seviye, unvan, başarım ve kart albümü ile uzun vadede oyuna bağlı kalmasını sağlar.

## 3. Klasik Oyundan Farkları (Özgün Özellikler)

| # | Özellik | Açıklama |
|---|---------|----------|
| 1 | **Ödül Kartları** | Oyun sonunda "Gecenin En Sinsi Vampiri", "Kurtarıcı Doktor" gibi koşullara bağlı kartlar kazanılır. Kartlar nadirlik seviyelerine sahiptir (Sıradan, Nadir, Destansı, Efsanevi). |
| 2 | **Kart Albümü** | Kartlar setler hâlinde toplanır; bir seti tamamlayan oyuncu başarım ve unvan kazanır. |
| 3 | **MVP Oylaması** | Oyun bitince oyuncular "en iyi blöf yapan" oyuncuyu oylar; kazanan özel bir kart alır. |
| 4 | **Mizgin Haberleri** | Sabah duyuruları kuru bir bildirim değil, köy gazetesi tarzında hikâyeleştirilmiş metinlerdir. |
| 5 | **Özgün Roller** | Klasik rollerin yanında Vampizgin'e özgü 6 rol: *Sarhoş Köylü*, *Mezar Kazıcı*, *Muhtar*, *Haberci* (Mizgin gazetesine anonim ihbar yazar), *Vampir Lordu* (Gözcüye köylü görünür) ve tek başına kazanmaya çalışan *Köy Delisi*. |
| 6 | **Seviye ve Unvanlar** | Oyuncular XP kazanır, seviye atlar, "Acemi Köylü" → "Gece Avcısı" gibi unvanlar alır. |

## 4. Hedef Kullanıcılar

- Arkadaş grubuyla bir araya gelip oyun oynamak isteyen üniversite öğrencileri ve gençler,
- Kart toplamayı ve rekabeti seven oyuncular,
- Oyunun içeriğini (kart, rol) tasarlamak isteyen içerik üreticileri.

## 5. Kullanıcı Rolleri (Özet)

Ayrıntı: `06-authentication-authorization.md`

| Sistem Rolü | Kısa Tanım |
|-------------|-----------|
| `admin` – Sistem Yöneticisi | Tüm sistemi yönetir; kullanıcı, rol, kart ve sezon yönetimi. |
| `designer` – Kart Tasarımcısı | Kartları, kart setlerini ve oyun içi karakter rollerini oluşturur/günceller. |
| `moderator` – Moderatör | Şikâyetleri inceler, kullanıcıları uyarır/askıya alır. |
| `player` – Oyuncu | Oda kurar, odaya katılır, oynar, kart toplar. |
| `spectator` – İzleyici | Herkese açık oyunları ve liderlik tablosunu yalnızca görüntüler. |

Ayrıca **oda bazlı** bir rol vardır: odayı kuran oyuncu o oyunun **Anlatıcısı** (narrator) olur. Anlatıcı oynamaz; tüm rolleri görür ve oyunu yönetir.

## 6. Kapsam

### Kapsam İçinde
- E-posta / şifre ile kayıt ve giriş, oturum yönetimi
- Çoklu rol ve yetki yönetimi (backend kuralları dâhil)
- Oda oluşturma, oda koduyla katılma, lobi
- Gizli rol dağıtımı, gece aksiyonları, Mizgin duyuruları, gündüz oylaması
- Oyun sonu sonuç ekranı, MVP oylaması, ödül kartı dağıtımı
- Kart koleksiyonu, albüm, kart detay
- Profil, oyun geçmişi, liderlik tablosu, arkadaşlar, bildirimler, ayarlar
- Yönetim panelleri: kullanıcı/rol, kart, oyun rolü, şikâyet, istatistik

### Kapsam Dışında (sonraki sürümler)
- Sesli sohbet
- Uygulama içi satın alma
- Yapay zekâ destekli anlatıcı
- Push bildirimleri (ilk sürümde uygulama içi bildirim yeterlidir)

## 7. Teknoloji Özeti

| Katman | Teknoloji |
|--------|-----------|
| Mobil | Flutter (Dart), Android (birincil), iOS (ikincil) |
| Backend | Firebase (Authentication, Cloud Firestore, Security Rules) |
| State yönetimi | Riverpod |
| Navigasyon | go_router |
| Dokümantasyon | Markdown (PDD) |

## 8. Başarı Kriterleri (Ders Gereksinimleri ile Eşleme)

| Gereksinim | Vampizgin'de karşılığı | Doküman |
|------------|------------------------|---------|
| En az 15 tablo/koleksiyon | 20 Firestore koleksiyonu | `04-database-design.md` |
| En az 15 ekran | 32 ekran (27'si zorunlu öncelikli) | `05-ui-ux-guidelines.md` |
| Online backend | Firebase Auth + Firestore | `03-technical-architecture.md` |
| Authentication | E-posta/şifre, oturum yönetimi | `06-authentication-authorization.md` |
| Authorization (backend'de) | Firestore Security Rules | `firestore.rules` |
| Çoklu rol | 5 sistem rolü + oda bazlı anlatıcı | `06-authentication-authorization.md` |
| Platform | Android (emülatör + gerçek cihaz) | `03-technical-architecture.md` |
| PDD dokümantasyonu | `docs/` klasörü | Bu klasör |
| Prompt takibi | `docs/prompt-log.md` | `docs/prompts/` |
