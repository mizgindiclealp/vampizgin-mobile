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

<!-- Sonraki kayıt P-003: prompts/01-project-setup.md -->
