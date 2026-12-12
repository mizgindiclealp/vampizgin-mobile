# Prompt 10 – Yönetim Panelleri

**Bağlam:** `modules/admin.md`, `06-authentication-authorization.md`, `04-database-design.md` (§4.2–4.4, 4.15–4.16, 4.18, 4.21, 4.24–4.25), `07-game-rules.md` (§3, §7)

---

```
# ROL
Sen deneyimli bir Flutter + Firebase geliştiricisisin. Vampizgin projesinde PDD yaklaşımıyla çalışıyoruz.

# BAĞLAM
[dosya içerikleri]

# GÖREV
1. Ekranlar S27 … S32 (modules/admin.md §3 davranışları, §3 form validasyonları).
2. S30'da canlı kart önizlemesi (Prompt 08'deki CardFace widget'ını yeniden kullan).
3. Rol değiştirme, uyarma, askıya alma, askı kaldırma işlemleri: ilgili doküman güncellemesi
   + moderation_logs kaydı + hedef kullanıcıya notification — hepsi TEK batch.
4. Rol & yetki matrisi düzenleyici (admin'in role.manage yetkisi kilitli).
5. Sezonu bitir / başlat (S27).
6. "Başlangıç verisini yükle" butonu (SeedService, Prompt 02).
7. Tüm yönetim rotaları için router guard (Prompt 04'te tanımlanan yetki tablosu).

# KISITLAR
- Silme yok; isActive=false (yumuşak silme).
- Her yıkıcı işlem onay diyaloğu ister.

# KABUL KRİTERLERİ
- T-AD-01 … T-AD-08 geçer.
- designer, moderator, player, spectator hesaplarıyla giriş yapıldığında her biri yalnızca
  yetkili olduğu yönetim bağlantılarını görür.
```
