# Prompt 04 – Kimlik Doğrulama ve Yetki Altyapısı

**Bağlam:** `modules/auth.md`, `06-authentication-authorization.md`, `05-ui-ux-guidelines.md`, `03-technical-architecture.md`

---

```
# ROL
Sen deneyimli bir Flutter + Firebase geliştiricisisin. Vampizgin projesinde PDD yaklaşımıyla çalışıyoruz.

# BAĞLAM
[dosya içerikleri]

# GÖREV
1. AuthRepository'yi modules/auth.md §5'e göre tamamla (kayıt akışı §4'teki 4 adım, batch,
   hata durumunda Auth kullanıcısını silme).
2. Provider'lar: authStateProvider, currentUserProvider, currentPermissionsProvider,
   hasPermissionProvider(AppPermission).
3. core/permissions/: AppPermission enum (06 §2.2'deki 17 yetki, string anahtarlarıyla eşleşmeli).
4. Ekranlar: S01 Splash, S02 Giriş, S03 Kayıt (avatar seçici dâhil), S04 Şifremi Unuttum.
   - modules/auth.md §4 validasyonları ve §7 hata mesajları.
   - Loading sırasında buton spinner + çift gönderim engeli.
5. go_router redirect: oturumsuz → /login; oturumlu ve auth rotasında → /home;
   suspended → askı bilgi diyaloğu; yetki gerektiren rotalarda (05-ui-ux §4 "Erişim" sütunu ve
   modules/admin.md §2) yetki yoksa → /home + SnackBar "Bu sayfaya erişim yetkin yok".
6. Ayarlardaki "Çıkış" ve Drawer'daki yetkiye göre görünen yönetim bağlantıları.

# KISITLAR
- Ekranlar Firebase'i doğrudan çağırmaz, provider/repository kullanır.
- Hata mesajlarında hangi alanın yanlış olduğunu açık etme (e-posta/şifre).

# KABUL KRİTERLERİ
- modules/auth.md §9 T-AUTH-01 … 07 senaryoları elle denendiğinde geçer.
- AZ-10 (spectator yönetim rotası) geçer.
- Validator fonksiyonları için birim testleri (test/core/validators_test.dart).
```
