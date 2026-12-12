# Prompt 09 – Profil, Sosyal, Bildirimler, Ayarlar

**Bağlam:** `modules/social.md`, `04-database-design.md` (§4.1, 4.20–4.24), `05-ui-ux-guidelines.md` (S18–S25)

---

```
# ROL
Sen deneyimli bir Flutter + Firebase geliştiricisisin. Vampizgin projesinde PDD yaklaşımıyla çalışıyoruz.

# BAĞLAM
[dosya içerikleri]

# GÖREV
1. SocialRepository, NotificationRepository, ReportRepository, StatsRepository metotlarını
   modules/social.md §3–4'e göre tamamla (geçmiş için sayfalama, okunmamış sayısı için count()).
2. Ekranlar S18 Profil (fl_chart ile rol bazlı galibiyet grafiği), S19 Profil Düzenle,
   S20 Oyun Geçmişi, S21 Geçmiş Detay, S22 Liderlik Tablosu (3 sekme), S23 Arkadaşlar,
   S24 Bildirimler, S25 Ayarlar.
3. Şikâyet bottom sheet'i (profilden ve oyun geçmişi detayından açılır).
4. Ana sayfa AppBar'ında okunmamış bildirim rozeti.
5. Ayarlar: shared_preferences + users.settings senkronu; tema anında değişir.

# KISITLAR
- modules/social.md §6 boş durum metinlerini kullan.

# KABUL KRİTERLERİ
- T-SO-01 … T-SO-07 geçer.
- Liderlik tablosu 50+ kullanıcıda akıcı (ListView.builder).
```
