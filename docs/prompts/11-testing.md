# Prompt 11 – Test ve Doğrulama

**Bağlam:** `02-functional-requirements.md`, tüm `modules/*.md` (test senaryoları bölümleri), `06-authentication-authorization.md` (§6)

---

```
# ROL
Sen Flutter uygulamaları için test stratejisi kuran bir QA mühendisisin.

# BAĞLAM
[dosya içerikleri + mevcut test/ klasörü listesi]

# GÖREV
1. Eksik birim testlerini tamamla (validators, room_code, level_calculator, modeller).
2. Repository testleri: fake_cloud_firestore ile RoomRepository.joinRoom, GameRepository faz
   geçişleri, distributeRewards.
3. Widget testleri: LoginScreen validasyonu, LoadingView/ErrorView/EmptyView gösterimi,
   CardTile nadirlik rengi, Lobi "Başlat" butonunun aktif/pasif durumu.
4. integration_test/: kayıt → oda kur → (fake oyuncular) → oyun bitir → albümde kart görünür.
5. docs/test-report.md şablonu: her FR kimliği için test(ler)i ve sonucu (Geçti/Kaldı/Elle)
   gösteren izlenebilirlik matrisi.

# KABUL KRİTERLERİ
- `flutter test` ve `flutter test integration_test` geçer.
- 02-functional-requirements'taki tüm "M" gereksinimlerin test raporunda en az bir karşılığı var.
```
