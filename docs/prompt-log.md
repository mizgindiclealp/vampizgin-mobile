# Prompt Kayıt Defteri (Prompt Log)

> Yapay zekâya verilen **her** prompt buraya kaydedilir: hangi aşamada, hangi doküman bağlamıyla, ne üretildi, ne düzeltildi. Böylece gereksinim → prompt → kod → test zinciri izlenebilir.

## Kayıt Şablonu

```
### P-XXX · <tarih> · <prompt dosyası>
- **Araç / model:** (ör. Claude, ChatGPT, Copilot)
- **Bağlam olarak verilen dokümanlar:**
- **Amaç:**
- **Üretilen / değişen dosyalar:**
- **İnceleme notları:** (hatalar, beklenmeyen değişiklikler, elle düzeltmeler)
- **Takip prompt'ları:** (düzeltme için verilen ek prompt'lar ve özetleri)
- **Doküman güncellemesi:** (varsa hangi doküman, neden)
- **Test sonucu:** (flutter analyze / flutter test / elle test)
- **Commit:**
```

---

## Kayıtlar

### P-001 · 2026-12-09 · (planlama)
- **Araç / model:** Claude
- **Amaç:** Proje konusunun belirlenmesi, sınıf listesindeki projelerden farklı bir fikir seçilmesi.
- **Sonuç:** "Vampir Köylü + ödül kartları" fikri seçildi, adı **Vampizgin** oldu. GitHub reposu açıldı, proje listesi dolduruldu.

### P-002 · 2026-12-12 · (dokümantasyon)
- **Araç / model:** Claude
- **Amaç:** PDD dokümanlarının ilk sürümünün hazırlanması.
- **Üretilen dosyalar:** `docs/01` … `docs/07`, `docs/modules/*`, `docs/prompts/*`, `firestore.rules` (taslak), `README.md`.
- **İnceleme notları:** Oyun kuralları, roller ve kart listesi Mizgin tarafından gözden geçirilecek.
- **Doküman güncellemesi:** —
- **Commit:** `docs: PDD dokümanlarının ilk sürümü`

### P-003 · 2026-12-12 · (dokümantasyon – yeni roller)
- **Araç / model:** Claude
- **Amaç:** Üç yeni karakter rolünün eklenmesi: **Köy Delisi** (tarafsız, oylamayla elenirse tek başına kazanır), **Haberci** (bir kez Mizgin gazetesine anonim ihbar yazar), **Vampir Lordu** (Gözcüye köylü görünür).
- **Değişen dosyalar:** `07-game-rules.md` (roller, dağılım, gece çözümleme, kazanma sırası, 3 yeni kart, kenar durumları), `04-database-design.md` (`neutral` takımı, `appearsAsTeam`, `winCondition`, `actionUses`, `herald_note`, `text`), `02-functional-requirements.md` (FR-GAME-14…16), `modules/game-engine.md` (T-GE-15…25), `modules/card-rewards.md` (T-CR-09…11), `modules/admin.md`, `prompts/02`, `prompts/05`, `prompts/07`, `firestore.rules`, `01-project-overview.md`, `README.md`.
- **Karar:** "Kanlı Ay" şans kartı (%3) olduğu gibi kalacak.
- **Commit:** `docs: Köy Delisi, Haberci ve Vampir Lordu rolleri eklendi`

### P-004 · 2026-12-18 · (ortam kurulumu)
- **Araç / model:** Claude
- **Amaç:** Geliştirme ortamının kurulması ve Firebase bağlantısının doğrulanması.
- **Yapılanlar:**
  - `flutter create --org com.mizgin --project-name vampizgin --platforms android,ios .`
  - Kullanıcı adındaki "İ" karakteri nedeniyle emülatör açılmıyordu → Android SDK `C:\Android\Sdk`, AVD `C:\Android\avd`, `PUB_CACHE=C:\pub-cache`, `GRADLE_USER_HOME=C:\gradle-home` olarak taşındı.
  - NDK 28.2.13676358 Android Studio SDK Manager ile kuruldu.
  - Firebase projesi `vampizgin` oluşturuldu; Authentication (E-posta/Şifre) ve Firestore (eur3, production mode) açıldı.
  - `flutterfire configure` yeni projeyi listeleyemediği için uygulamalar `firebase apps:create` ile kaydedildi, `lib/firebase_options.dart` `firebase apps:sdkconfig` çıktısından elle yazıldı.
  - `lib/main.dart` geçici bağlantı testi: Firestore sunucusuna ulaşıldı (permission-denied = beklenen).
- **Doküman güncellemesi:** —
- **Commit:** `chore: Flutter projesi oluşturuldu ve Firebase bağlantısı kuruldu`

### P-005 · 2026-12-19 · prompts/01-project-setup.md
- **Araç / model:** Claude
- **Bağlam olarak verilen dokümanlar:** 01-project-overview, 03-technical-architecture, 05-ui-ux-guidelines (§1–4)
- **Amaç:** Proje iskeleti: klasör yapısı, tema, router, ortak durum ekranları, sabitler.
- **Üretilen / değişen dosyalar:** `lib/main.dart`, `lib/app.dart`, `lib/core/theme/{app_colors,app_theme}.dart`, `lib/core/constants/{strings,collections}.dart`, `lib/core/router/{app_routes,app_router}.dart`, `lib/screens/{placeholder_screen,shell/main_shell,dev/dev_screen_index}.dart`, `lib/widgets/state_views/{loading,error,empty}_view.dart`, `pubspec.yaml` (assets, flutter_riverpod, go_router, google_fonts), boş katman klasörleri.
- **İnceleme notları:**
  - `google_fonts` 9.x yeni `material_ui` paketini kullanıyor; Flutter 3.47'deki `TextTheme` ile tür uyuşmazlığı → derleme hatası. Sürüm `">=6.0.0 <9.0.0"` olarak sabitlendi.
  - Windows'ta `flutter pub add "paket:<sürüm"` çalışmıyor (`<` işareti cmd tarafından yönlendirme sanılıyor) → sürüm `pubspec.yaml`'a elle yazıldı.
  - Lint düzeltmeleri: `prefer_initializing_formals` (AppRoute.demoPath), gereksiz `!` kaldırıldı.
  - Prompt'ta olmayan ek: geliştirme amaçlı **Ekran Haritası** (`/dev/screens`) – teslimden önce kaldırılacak.
- **Doküman güncellemesi:** 03-technical-architecture §2'ye google_fonts sürüm notu eklendi.
- **Test sonucu:** `flutter run` başarılı; koyu tema, Cinzel başlıklar, 4 sekmeli alt navigasyon çalışıyor.
- **Commit:** `feat(core): proje iskeleti, tema ve 32 rota (prompts/01-project-setup.md)`

<!-- Sonraki kayıt P-006: prompts/02-models-and-database.md -->
