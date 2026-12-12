# Prompt 01 – Proje Kurulumu

**Bağlam:** `01-project-overview.md`, `03-technical-architecture.md`, `05-ui-ux-guidelines.md` (§1–3)
**Ön koşul (elle yapılacak):**
1. `flutter create --org com.mizgin --project-name vampizgin .` (repo kökünde)
2. Firebase Console'da `vampizgin` projesi → Authentication (E-posta/Şifre aktif) → Firestore (test değil, **production mode**, bölge `eur3`).
3. `dart pub global activate flutterfire_cli` → `flutterfire configure` (Android + iOS).

---

```
# ROL
Sen deneyimli bir Flutter + Firebase geliştiricisisin. Vampizgin projesinde PDD yaklaşımıyla çalışıyoruz.

# BAĞLAM
[01-project-overview.md, 03-technical-architecture.md, 05-ui-ux-guidelines.md içerikleri]

# GÖREV
Yeni oluşturulmuş Flutter projesini mimari dokümana göre hazırla:
1. pubspec.yaml: 03-technical-architecture.md §2'deki paketleri ekle (güncel kararlı sürümler),
   flutter_lints, build_runner, freezed, json_serializable dev bağımlılıkları.
   assets/cards/, assets/roles/, assets/avatars/, assets/sounds/ klasörlerini tanımla.
2. §3'teki klasör yapısını oluştur (boş klasörlere .gitkeep).
3. main.dart: Firebase.initializeApp (firebase_options.dart), ProviderScope, dikey yönlendirme kilidi.
4. app.dart: MaterialApp.router, koyu/açık tema.
5. core/theme/app_theme.dart: 05-ui-ux §1'deki renk paleti, Cinzel + Inter (google_fonts),
   buton/kart/input temaları, nadirlik renkleri için RarityColors extension.
6. core/router/app_router.dart: 05-ui-ux §4'teki TÜM rotaları tanımla; ekranlar henüz yoksa
   ekran adını ortada gösteren PlaceholderScreen kullan. Alt navigasyonlu ShellRoute
   (Ana Sayfa, Albüm, Liderlik, Profil). Guard'ları şimdilik boş bırak (TODO: prompt 04).
7. widgets/state_views/: LoadingView (dönen ay ikonu), ErrorView(message, onRetry),
   EmptyView(icon, title, message, action?).
8. core/constants/strings.dart (uygulama adı, genel metinler), collections.dart (04-database-design
   §2'deki 25 koleksiyon adı sabit olarak).
9. analysis_options.yaml: flutter_lints.

# KISITLAR
- Dokümanda olmayan paket ekleme.
- Ekran içerikleri yazma; yalnızca iskelet.

# ÇIKTI
Her dosyanın tam yolu ve tam içeriği. Çalıştırma komutları.

# KABUL KRİTERLERİ
- `flutter analyze` uyarısız.
- Uygulama Android emülatörde açılır, alt navigasyon 4 sekme arasında geçer.
- Koyu tema varsayılan; renkler dokümanla aynı.
- 32 rotanın hepsi tanımlı.
```
