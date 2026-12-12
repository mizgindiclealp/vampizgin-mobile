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

<!-- Sonraki kayıt P-004: prompts/01-project-setup.md -->
