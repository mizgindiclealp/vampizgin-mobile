# Prompt 05 – Oyun Motoru Çekirdeği (Saf Dart)

**Bağlam:** `07-game-rules.md` (tamamı), `modules/game-engine.md` (§2, §9), `modules/card-rewards.md` (§4.1), `03-technical-architecture.md`

> Bu prompt projenin en kritik adımıdır. Önce testler, sonra kod (TDD) istenir.

---

```
# ROL
Sen deneyimli bir Dart geliştiricisi ve test odaklı yazılım geliştirme (TDD) uzmanısın.

# BAĞLAM
[dosya içerikleri]

# GÖREV
lib/game_engine/ altında 07-game-rules.md kurallarını uygulayan SAF DART motoru yaz.
1. ÖNCE test/game_engine/ altına modules/game-engine.md §9'daki T-GE-01 … T-GE-25 ve
   modules/card-rewards.md §8'deki T-CR-01 … T-CR-07, T-CR-09 … T-CR-11 testlerini yaz.
2. SONRA testleri geçirecek implementasyonu yaz:
   - engine_models.dart (GameSettings, GameRoleDef, AssignedRole, GameState, NightAction, Vote,
     SecretState, NightResult, VoteResult, PrivateResult, GameSummary, PlayerSummary, RewardResult)
   - role_distributor.dart, night_resolver.dart, vote_resolver.dart, win_checker.dart,
     mizgin_narrator.dart (07 §4.4 şablonları + en az 5 ölüm, 3 kurtuluş, 3 oylama şablonu,
     Okur İhbarı kutusu, Köy Delisi zafer metni),
     reward_calculator.dart, level_calculator.dart
3. Tüm rastgelelik dışarıdan verilen Random ile (test edilebilirlik).
4. Her public metodun üstüne ilgili kural bölümü ve gereksinim kimliği: // 07 §4.3, FR-GAME-04

# KISITLAR
- package:flutter, cloud_firestore veya başka Firebase paketi IMPORT EDİLEMEZ.
- Kurallar 07-game-rules.md'de yazdığı gibi uygulanır; belirsizlik görürsen ÖNCE sor.
- Motor modelleri lib/models/ (Firestore modelleri) ile karıştırılmaz; dönüşüm repository'de yapılır.

# KABUL KRİTERLERİ
- `flutter test test/game_engine` tümü geçer.
- Kapsam (coverage) game_engine için ≥ %90 (`flutter test --coverage`).
- Mizgin metinlerinde boş {placeholder} kalmaz.
```
