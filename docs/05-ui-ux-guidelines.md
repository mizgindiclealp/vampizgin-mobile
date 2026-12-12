# 05 – UI / UX Kılavuzu ve Ekran Listesi

> Toplam **32 ekran** tanımlanmıştır. "Öncelik M" olan **27 ekran** ilk teslimde zorunludur (ders şartı: en az 15).

## 1. Görsel Kimlik

### 1.1 Tema: "Gotik Köy Gecesi"
Varsayılan tema **koyu**dur. Oyun bir köyde, gece geçer; arayüz mum ışığı, ay ve kan kırmızısı vurgularla bu hissi verir. Açık tema "gündüz" hissi verir ve ayarlardan seçilebilir.

### 1.2 Renk Paleti

| Token | Koyu tema | Kullanım |
|-------|-----------|----------|
| `background` | `#0F0D14` | Ana arka plan (gece göğü) |
| `surface` | `#1C1824` | Kartlar, paneller |
| `primary` | `#B3122E` | Kan kırmızısı – ana butonlar, vampir vurguları |
| `secondary` | `#E8B04B` | Mum ışığı altını – köy vurguları, XP, ödüller |
| `moon` | `#C9C6D9` | İkincil metin, ay ikonları |
| `onBackground` | `#F2EEF7` | Ana metin |
| `success` | `#3FA37A` | Kurtarıldı, kazandı |
| `error` | `#E5484D` | Hata mesajları |

Nadirlik renkleri: **Sıradan** `#9AA0A6` · **Nadir** `#3B82F6` · **Destansı** `#A855F7` · **Efsanevi** `#E8B04B` (parıltı efektli)

### 1.3 Tipografi
- Başlıklar: **Cinzel** (gotik, serif) – `google_fonts`
- Gövde metni: **Inter**
- Mizgin duyuruları: **Cinzel**, italik, eski gazete hissi

### 1.4 Boşluk ve Köşe
- 8 px grid sistemi (4, 8, 16, 24, 32)
- Kart köşe yarıçapı 16, buton yarıçapı 12
- Dokunma alanları en az 48×48

## 2. Ortak UX Kuralları

| Kural | Açıklama |
|-------|----------|
| **Loading** | Veri yüklenirken `LoadingView` (dönen ay animasyonu). Liste ekranlarında iskelet (skeleton) görünüm. |
| **Error** | `ErrorView`: ikon + Türkçe hata mesajı + "Tekrar dene" butonu. |
| **Empty** | `EmptyView`: temaya uygun illüstrasyon + açıklama + varsa eylem butonu (ör. "Henüz kartın yok. Bir oyun oyna!"). |
| **Form doğrulama** | Hatalar alanın altında, kullanıcı yazarken değil alandan çıkınca gösterilir. |
| **Onay** | Geri alınamaz işlemler (oyuncu at, oyunu iptal et, kullanıcı askıya al) onay diyaloğu ister. |
| **Geri bildirim** | Başarılı işlemler `SnackBar` ile bildirilir. |
| **Responsive** | `LayoutBuilder` ile 600 px üzeri genişlikte iki sütunlu düzen (tablet). Kart albümü ızgarası: telefonda 3, tablette 5 sütun. |
| **Erişilebilirlik** | Tüm ikon butonlarda `tooltip`/`semanticLabel`. Renk tek başına anlam taşımaz (nadirlik hem renk hem metin). |
| **Oyun gizliliği** | Rol ekranı "basılı tut ve gör" ile açılır; yanındaki kişi rolü göremesin diye. |

## 3. Navigasyon Yapısı

```
Splash
  ├─(oturum yok)─► Login ◄─► Register
  │                 └─► Forgot Password
  └─(oturum var)─► Ana Kabuk (Bottom Navigation)
                    ├── 🏠 Ana Sayfa ─► Oda Kur / Odaya Katıl ─► Lobi ─► Oyun akışı
                    ├── 🃏 Albüm ─► Kart Detay
                    ├── 🏆 Liderlik
                    └── 👤 Profil ─► Profil Düzenle / Oyun Geçmişi / Arkadaşlar / Ayarlar
                    🔔 (AppBar) Bildirimler
                    🛡️ (Drawer, yalnızca yetkili rollerde) Yönetim Paneli

Oyun akışı:
Lobi ─► Rol Gösterimi ─► Gece ⇄ Mizgin Sabahı ⇄ Gündüz/Oylama ─► Oyun Sonu ─► Kart Ödülü ─► Lobi
Anlatıcı: Lobi ─► Anlatıcı Paneli (tüm fazlar) ─► Oyun Sonu
```

- Oyun ekranlarında sistem "geri" tuşu oyundan çıkış onayı ister.
- Yönetim ekranları `go_router` guard'ı ile korunur; yetkisi olmayan kullanıcı `Ana Sayfa`ya yönlendirilir (backend kuralları ayrıca korur).

## 4. Ekran Listesi

| ID | Ekran | Rota | Erişim | Öncelik | Modül dokümanı |
|----|-------|------|--------|---------|----------------|
| S01 | Splash | `/` | Herkes | M | auth |
| S02 | Giriş | `/login` | Misafir | M | auth |
| S03 | Kayıt | `/register` | Misafir | M | auth |
| S04 | Şifremi Unuttum | `/forgot-password` | Misafir | S | auth |
| S05 | Ana Sayfa (Dashboard) | `/home` | Giriş yapmış | M | room-lobby |
| S06 | Oda Kur | `/room/create` | player+ | M | room-lobby |
| S07 | Odaya Katıl | `/room/join` | player+ | M | room-lobby |
| S08 | Lobi | `/room/:roomId` | Oda üyesi | M | room-lobby |
| S09 | Rol Gösterimi | `/game/:gameId/role` | Oyuncu | M | game-engine |
| S10 | Gece Ekranı | `/game/:gameId` (faz: night) | Oyuncu | M | game-engine |
| S11 | Mizgin Sabahı | `/game/:gameId` (faz: morning) | Oyuncu | M | game-engine |
| S12 | Gündüz ve Oylama | `/game/:gameId` (faz: day/voting) | Oyuncu | M | game-engine |
| S13 | Anlatıcı Paneli | `/game/:gameId/narrator` | Anlatıcı | M | game-engine |
| S14 | Oyun Sonu ve MVP | `/game/:gameId/result` | Oyuncu, anlatıcı | M | card-rewards |
| S15 | Kart Ödülü (Paket Açma) | `/game/:gameId/rewards` | Oyuncu | M | card-rewards |
| S16 | Kart Albümü | `/cards` | Giriş yapmış | M | card-rewards |
| S17 | Kart Detay | `/cards/:cardId` | Giriş yapmış | M | card-rewards |
| S18 | Profil | `/profile/:uid` | Giriş yapmış | M | social |
| S19 | Profil Düzenle | `/profile/edit` | Kendisi | M | social |
| S20 | Oyun Geçmişi | `/history` | Kendisi | M | social |
| S21 | Oyun Geçmişi Detay | `/history/:gameId` | Katılımcı | S | social |
| S22 | Liderlik Tablosu | `/leaderboard` | Herkes (spectator dâhil) | M | social |
| S23 | Arkadaşlar | `/friends` | player+ | S | social |
| S24 | Bildirimler | `/notifications` | Giriş yapmış | M | social |
| S25 | Ayarlar | `/settings` | Giriş yapmış | M | social |
| S26 | Nasıl Oynanır | `/rules` | Herkes | S | game-engine |
| S27 | Yönetim Paneli / İstatistikler | `/admin` | admin | M | admin |
| S28 | Kullanıcı ve Rol Yönetimi | `/admin/users` | admin | M | admin |
| S29 | Kart Yönetimi (Liste) | `/admin/cards` | designer, admin | M | admin |
| S30 | Kart Oluştur / Düzenle | `/admin/cards/edit/:cardId?` | designer, admin | M | admin |
| S31 | Karakter Rolü Yönetimi | `/admin/game-roles` | designer, admin | S | admin |
| S32 | Şikâyet Yönetimi | `/admin/reports` | moderator, admin | M | admin |

## 5. Önemli Ekranların Davranışları

### S05 – Ana Sayfa
- Üstte: avatar, kullanıcı adı, seviye çubuğu, unvan, okunmamış bildirim rozeti.
- Büyük iki buton: **"Oda Kur"** (kırmızı) ve **"Odaya Katıl"** (altın).
- "Açık Odalar" listesi (herkese açık, `open` durumundaki odalar).
- "Son Kazandığın Kart" mini vitrin.
- `spectator` rolünde oda kur/katıl butonları yerine "Açık odaları görüntüle" listesi, kart kataloğu ve liderlik tablosu gösterilir.

### S08 – Lobi
- Oda kodu büyük puntoyla + kopyala + QR.
- Oyuncu listesi (avatar, ad, hazır durumu). Anlatıcı başta, "Anlatıcı" etiketiyle.
- Anlatıcı: ayarlar çarkı, oyuncu atma, **"Oyunu Başlat"** (≥5 oyuncu ve herkes hazır olduğunda aktif).
- Oyuncu: "Hazırım" anahtarı, "Odadan Çık".

### S09 – Rol Gösterimi
- Ters çevrilmiş bir kart. "Basılı tut" → kart döner, rol görseli, adı, takımı, kural metni görünür.
- Vampirse alt kısımda diğer vampirlerin adları.
- "Gördüm" butonu.

### S10 – Gece
- Ekran kararır, ay animasyonu, geri sayım.
- Gece aksiyonu varsa: canlı oyuncu ızgarası, hedef seçimi, "Onayla".
- Aksiyonu yoksa: "Köy uyuyor… Gözlerini kapat 🌙" mesajı (yanındakiler rolünü anlamasın diye herkesin ekranı benzer görünür; aksiyonsuz oyuncular da sahte bir "rüya" seçimi yapar).
- Vampirler için "Vampir Fısıltısı" sohbet sekmesi.
- Gözcü sonucu bir sonraki sabah özel bir pencereyle gösterilir.

### S11 – Mizgin Sabahı
- Eski gazete görünümünde "VAMPİZGİN GAZETESİ – Gün {n}" başlıklı duyuru.
- Ölen oyuncunun avatarı gri ve çatlak efektli.
- Avcı öldüyse Avcıya hedef seçme penceresi.

### S12 – Gündüz ve Oylama
- Gündüz: tartışma sayacı, canlı/ölü oyuncu listesi, genel sohbet (opsiyonel).
- Oylama: oyuncu kartlarına dokunarak oy, "Pas geç". Oy verdikten sonra "Oyun alındı".
- Sonuç: oy dağılımı çubuk grafik, elenen oyuncu.

### S13 – Anlatıcı Paneli
- Tüm oyuncular + gerçek rolleri + canlılık durumu.
- Faza göre: gelen gece aksiyonları listesi / oylar canlı sayım.
- Butonlar: **"Geceyi Çöz"**, **"Sabahı Başlat"**, **"Oylamayı Başlat"**, **"Oylamayı Bitir"**, "Duraklat", "Oyunu İptal Et".
- Önerilen sonuç önizlemesi (ör. "Ahmet ölecek – Doktor korumadı") ve onay.

### S14 – Oyun Sonu ve MVP
- Kazanan takım büyük animasyonla.
- Tüm oyuncuların rolleri açıklanır (Sarhoş Köylü için "Aslında sarhoştun! 🍷").
- MVP oylaması: 60 sn.
- XP kazancı ve seviye çubuğu animasyonu.

### S15 – Kart Ödülü
- Her yeni kart için kapalı kart → dokun → parıltı + dönme animasyonu → kart yüzü.
- Nadirliğe göre efekt şiddeti artar (Efsanevi: altın parçacıklar).
- "Albüme Git" / "Lobiye Dön".

### S16 – Kart Albümü
- Set sekmeleri, nadirlik filtresi, "Sadece sahip olduklarım" anahtarı.
- Izgara; sahip olunmayan kartlar silüet + kilit.
- Set ilerleme çubuğu: "7/10".
