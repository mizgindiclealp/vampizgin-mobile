# Prompt 08 – Oyun Sonu, Ödül Kartları ve Albüm

**Bağlam:** `modules/card-rewards.md`, `07-game-rules.md` (§6–8), `04-database-design.md` (§4.14–4.20), `05-ui-ux-guidelines.md` (S14–S17)

---

```
# ROL
Sen deneyimli bir Flutter + Firebase geliştiricisisin ve oyun arayüzü animasyonlarında deneyimlisin.

# BAĞLAM
[dosya içerikleri]

# GÖREV
1. GameRepository.distributeRewards: modules/card-rewards.md §4 adım 3'teki sıra
   (önce oyunu finished yap, sonra tek batch ile ödüller). rewardsDistributed bayrağı ve tekrar deneme.
2. CardRepository: watchActiveCards, watchSets, watchMyCards, markSeen, setShowcase.
3. Ekranlar:
   - S14 Oyun Sonu ve MVP: kazanan animasyonu, rol açıklamaları, MVP oylaması (60 sn), XP çubuğu.
   - S15 Kart Ödülü: flutter_animate ile kapalı kart → dokun → dönme + nadirliğe göre parıltı.
     Efsanevi kartta altın parçacık efekti.
   - S16 Kart Albümü: set sekmeleri, nadirlik filtresi, silüet kartlar, set ilerleme çubuğu,
     tablette 5 sütun.
   - S17 Kart Detay: çevrilebilir kart (ön görsel, arka lore), "Vitrine koy".
4. widgets/cards/: CardTile, CardFace, CardBack, RarityFrame (yeniden kullanılabilir).
5. Asset yoksa yer tutucu çerçeve (modules/card-rewards.md §5 madde 3).

# KISITLAR
- Ödül hesaplaması yalnızca RewardCalculator (game_engine) ile.
- Batch başına 500 yazma sınırı aşılmamalı (yorumla hesapla).

# KABUL KRİTERLERİ
- T-CR-05, T-CR-06, T-CR-08 uygulama üzerinde geçer.
- Bir oyun sonunda her oyuncu ≥1 kart görür (participation aktifken).
- Albüm boş/yükleniyor/hata durumları.
```
