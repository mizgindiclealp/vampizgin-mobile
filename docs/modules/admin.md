# Modül: Yönetim Panelleri (admin)

## 1. Amaç ve Kapsam
Admin, Kart Tasarımcısı ve Moderatör rollerinin sistemi yönettiği ekranlar: istatistikler, kullanıcı/rol yönetimi, kart ve karakter rolü içerik yönetimi (CRUD), şikâyet/moderasyon, sezon yönetimi.

**Gereksinimler:** FR-ADMIN-01 … 11

## 2. Erişim
Ana kabukta **Drawer** içinde "Yönetim" bölümü; kullanıcının yetkisi olan bağlantılar görünür. Her rota `go_router` guard'ı ile, her yazma işlemi Security Rules ile korunur.

| Ekran | Gerekli yetki |
|-------|---------------|
| S27 Yönetim Paneli / İstatistik | `stats.read` |
| S28 Kullanıcı ve Rol Yönetimi | `user.read_all` (görüntüleme), `user.role_change` (rol değiştirme), `role.manage` (matris sekmesi) |
| S29 Kart Yönetimi (Liste) | `card.create` veya `card.update` |
| S30 Kart Oluştur/Düzenle | `card.create` / `card.update` |
| S31 Karakter Rolü Yönetimi | `game_role.manage` |
| S32 Şikâyet Yönetimi | `report.manage` |

## 3. Ekran Davranışları

### S27 – Yönetim Paneli / İstatistikler
- Özet kartları: toplam kullanıcı, son 7 gün oyun sayısı, aktif oda, açık şikâyet.
- Grafikler (`fl_chart`): köy vs vampir kazanma oranı (pasta), günlük oyun sayısı (çizgi, son 14 gün), en çok kazanılan 5 kart (çubuk), rol bazlı kazanma oranı.
- Veri: Firestore `count()` toplama sorguları + son 200 `finished` oyunun istemcide özetlenmesi.
- Sezon kartı: aktif sezon, "Sezonu Bitir" (ilk 10'u `seasons.topPlayers`'a arşivler, yeni sezon oluşturur) – `season.manage`.
- "Başlangıç verisini yükle" (yalnızca koleksiyonlar boşsa görünür).

### S28 – Kullanıcı ve Rol Yönetimi
- Sekme 1 – Kullanıcılar: arama (username), rol filtresi, durum filtresi. Satır: avatar, ad, rol rozeti, durum.
- Kullanıcı detay sayfası (alt sayfa): rol değiştir (dropdown + onay) → `users.role` + `moderation_logs` (`role_change`, eski/yeni değer).
- Sekme 2 – Rol & Yetki Matrisi: satır yetki, sütun rol, onay kutuları. `admin` rolünün `role.manage` yetkisi kaldırılamaz (kilitli).

### S29 / S30 – Kart Yönetimi
- Liste: set ve nadirlik filtresi, pasif kartları göster anahtarı, arama. Satır: küçük görsel, ad, nadirlik rozeti, set, awardRule, aktiflik anahtarı.
- Form alanları ve validasyon:

| Alan | Kural |
|------|-------|
| name | 3–40 karakter, zorunlu |
| lore | 10–300 karakter |
| setId | aktif setlerden biri, zorunlu |
| rarity | enum |
| awardRule | enum (07-game-rules §7) |
| dropChance | yalnızca `lucky_drop` için, 0.001–0.2 |
| imageAsset | uygulamadaki `assets/cards/` listesinden seçim, önizleme |
| relatedGameRoleId | opsiyonel |

- Form altında canlı **kart önizleme** (nadirlik çerçevesiyle).
- "Sil" = `isActive:false` (onay diyaloğu). Kazanılmış kartlar albümde görünmeye devam eder.
- Aynı ekranın "Setler" sekmesi: set CRUD (`card_set.manage`).

### S31 – Karakter Rolü Yönetimi
- Liste + form: ad, takım (`village`/`vampire`/`neutral`), sorguda görünen takım, kazanma koşulu (`team`/`voted_out`), gece aksiyonu (mevcut tiplerden), kullanım hakkı, görünen rol, oy ağırlığı (1–3), herkese açık mı, min. oyuncu, açıklama, görsel.
- Uyarı: "Yeni bir gece aksiyonu tipi eklemek uygulama güncellemesi gerektirir."
- Temel roller (vampire, villager) pasifleştirilemez.

### S32 – Şikâyet Yönetimi
- Sekmeler: Açık / İncelemede / Kapalı. Satır: şikâyet eden → şikâyet edilen, neden, tarih.
- Detay: açıklama, varsa ilgili oyunun olay günlüğü, şikâyet edilenin geçmiş şikâyet sayısı.
- Aksiyonlar: "Üstlen" (`in_review`, `assignedTo`), "Uyar", "Askıya al" (1 gün / 7 gün / kalıcı), "Reddet". Her aksiyon: `reports` güncellenir + `users.status` + `moderation_logs` + şikâyet edilene `notifications` (`moderation`).
- Askıyı kaldırma: kullanıcı detayından.

### 3.1 Uygulama notları (P-014)
- Grafikler `fl_chart` yerine yatay/dikey çubuklarla çizildi (ek paket yok). "En çok kazanılan 5 kart" grafiği yerine "En çok oynanan roller" kullanıldı: kart sayımı tüm kullanıcıların alt koleksiyonlarında collectionGroup sorgusu ve ek kural gerektiriyordu.
- Kart görselleri emoji sanatıdır; `imageAsset` dosya adı `CardArt` sözlüğündeki anahtarı seçer (S30'da 23 görsel arasından seçim).
- Süreli askı, `suspendedUntil` geçince kendiliğinden biter (`isActiveUser()` kuralı + istemcideki `isSuspendedNow`); ayrıca bir zamanlayıcı gerekmez.
- Kurallarla ek korumalar: kimse kendi rolünü değiştiremez / kendini moderasyona alamaz; admin yapmak ve adminin rolünü değiştirmek yalnızca admin'e açık; adminler moderasyona tabi değildir.
- Sezon bitişi: `seasons` arşivi + yeni sezon tek batch; sezon puanlarının sıfırlanması 450'lik batch'lerle (kural: yalnızca `seasonXp/seasonWins/seasonId` ve yalnızca 0'a).
- Moderatör, şikâyeti incelerken ilgili oyunun olay günlüğünü okuyabilir (`events` kuralına `report.manage` eklendi).
- Pasif kartlar `cardsProvider` ile gelir; albüm yalnızca aktif veya sahip olunan kartları gösterir (T-AD-02).
- "Başlangıç verisini yükle" S27'ye taşındı; Ekran Haritası'ndan kaldırıldı.

## 4. Test Senaryoları
| # | Senaryo | Beklenen |
|---|---------|----------|
| T-AD-01 | designer kart oluşturur | Kart listede, albümde silüet olarak görünür |
| T-AD-02 | Kart pasifleştirilir | Yeni oyunlarda verilmez, sahiplerin albümünde kalır |
| T-AD-03 | player `/admin/cards` rotasına gider | Ana sayfaya yönlendirilir |
| T-AD-04 | admin bir kullanıcıyı moderator yapar | Kullanıcı Drawer'da "Şikâyetler"i görür, log oluşur |
| T-AD-05 | moderator kullanıcıyı 1 gün askıya alır | Kullanıcı oda kuramaz, bildirim alır |
| T-AD-06 | admin matriste player'dan `room.create` kaldırır | Player'ların "Oda Kur" butonu kaybolur, backend de reddeder |
| T-AD-07 | Form validasyonu (boş ad) | Kaydet pasif / hata mesajı |
| T-AD-08 | İstatistik ekranı, hiç oyun yok | Grafiklerde EmptyView |
