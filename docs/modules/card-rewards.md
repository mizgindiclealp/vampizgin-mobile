# Modül: Oyun Sonu, Ödül Kartları ve Albüm (card-rewards)

## 1. Amaç ve Kapsam
Vampizgin'i klasik Vampir Köylü'den ayıran modül: oyun sonu sonuçları, MVP oylaması, XP/seviye, **kendi tasarlanmış koleksiyon kartlarının** ödül olarak verilmesi, kart açma deneyimi, albüm ve başarımlar.

**Gereksinimler:** FR-REWARD-01 … 07, FR-CARD-01 … 05

## 2. Veri Modelleri
`cards`, `card_sets`, `user_cards`, `achievements`, `user_achievements`, `user_stats`, `mvp_votes`, `notifications` – bkz. `04-database-design.md`.

## 3. Ekranlar
| ID | Ekran | Davranış |
|----|-------|----------|
| S14 | Oyun Sonu ve MVP | Kazanan takım animasyonu, rol açıklama listesi, MVP oylaması (60 sn), XP özeti. Anlatıcı "Ödülleri Dağıt" der. |
| S15 | Kart Ödülü | `rewards` hazır olunca: yeni kartlar sırayla kart açma animasyonuyla. Sonra "Albüme Git" / "Lobiye Dön". |
| S16 | Kart Albümü | Set sekmeleri, nadirlik filtresi, sahip olunan/olunmayan, set ilerlemesi. |
| S17 | Kart Detay | Büyük kart görseli (dokununca döner: arkada lore), nadirlik, set, kazanma koşulu metni, adet, ilk kazanma tarihi, "Vitrine koy". |

## 4. Ödül Dağıtım Akışı (anlatıcı cihazında)
1. `WinChecker` kazanan döndürür → game `phase=mvp_voting`, `phaseEndsAt=+60sn`, tüm roller `players.revealedRoleId` ile açıklanır.
2. Oyuncular `mvp_votes/{uid}` yazar.
3. Anlatıcı "Ödülleri Dağıt" der (veya süre dolar):
   1. MVP hesaplanır → `games.mvpIds`.
   2. `games.status = 'finished'`, `phase = 'finished'`, `winnerTeam`, `finishedAt` **(önce bu yazılır; kurallar `finished` oyunu şart koşar)**.
   3. `RewardCalculator.calculate(gameSummary, activeCards, rng)` → her oyuncu için `{ xp, cardIds[], statsDelta, newAchievementIds[] }`.
   4. Tek batch (oyuncu başına ~5 yazma; 16 oyuncuda ~80 < 500 limit):
      - `user_cards/{cardId}`: yoksa oluştur (`count:1, isNew:true`), varsa `count+1` (`FieldValue.increment`), `lastGameId`.
      - `user_stats/{uid}`: xp, level, title, gamesPlayed, wins, winsByRole, mvpCount, seasonXp, `lastGameId`.
      - `user_achievements/{id}` (yeniyse).
      - `notifications`: "Yeni kart kazandın: {kart}".
   5. `events`: `game_over` (+ ödül özeti `data.rewards`).
4. Oyuncular `game_over` olayını görünce S15'e geçer; kendi ödüllerini `data.rewards[myUid]`'den okur.
5. Oda `open`, üyeler `isReady=false`.

### 4.0 Uygulama notları (P-012)
- Dağıtım: `NarratorRepository.distributeRewards` – (1) oyunu `finished` yap, (2) kart/set/başarım kataloğunu oku, (3) olaylardan özet çıkar (`lib/services/reward_summary.dart`) ve motorla hesapla, (4) tek batch: kartlar, `user_stats`, başarımlar, bildirim, ödül özeti olayı (`game_over.data.rewards`), oda yeniden açılır.
- Oyuncular kendi ödüllerini `game_over` olayındaki `rewards[uid]` alanından okur (S14, S15).
- Botlara kart/istatistik yazılmaz.
- Kart görseli yoksa nadirlik renginde emojili tasarım gösterilir (`lib/widgets/cards/game_card_view.dart`); `assets/cards/<id>.png` eklendiğinde otomatik kullanılır.

### 4.1 RewardCalculator (saf Dart)
```dart
class GameSummary { winnerTeam; players: List<PlayerSummary>; mvpIds; }
class PlayerSummary { uid; gameRoleId; team; survived; receivedVotesTotal;
                      doctorSaves; seerFoundVampire; hunterShotVampire;
                      jesterVotedOut; heraldTargetWasVampire; lordInspectedBySeer; }

RewardResult calculate(GameSummary g, List<CardDef> activeCards, Random rng);
```
- `awardRule` → koşul fonksiyonu eşlemesi (`07-game-rules.md` §7).
- Köy Delisi kazandığında yalnızca Köy Delisi "kazanan" sayılır; diğer herkes kaybeden istatistiği alır.
- XP: §6 tablosu. Seviye: `floor(sqrt(xp/50))+1`. Unvan: §8.
- Başarımlar: güncel istatistik + yeni kartlar sonrası koşul kontrolü; `set_complete` için kullanıcının sahip olduğu kart kimlikleri ödül hesaplanmadan önce okunur.

## 5. Kart Tasarım Süreci (Mizgin'in kartları)
1. Kart görselleri tasarlanır (Canva/Figma, 600×840 px, PNG) → `assets/cards/` → `pubspec.yaml`.
2. Tasarımcı rolüyle S30 ekranından kart dokümanı oluşturulur, `imageAsset` listeden seçilir.
3. Asset uygulamada yoksa (eski sürüm) kart nadirlik rengiyle bir yer tutucu çerçeve ve adıyla gösterilir.

İlk set **"Köyün İlk Gecesi"** – 13 kart (`07-game-rules.md` §7 tablosu).

## 6. Yetkilendirme
- Kart kataloğunu okuma: `card.read` (spectator dâhil herkes).
- `user_cards`, `user_stats`, `user_achievements` yazma: yalnızca bitmiş oyunun anlatıcısı, yalnızca katılımcılar için (kurallar).
- Sahibi yalnızca `isNew` alanını değiştirebilir.

## 7. Boş ve Hata Durumları
- Albüm boş: "Henüz kartın yok. İlk oyununu oyna, ilk kartını kazan! 🃏" + "Oda Kur".
- Ödül yazımı başarısız: anlatıcıya "Ödüller dağıtılamadı – Tekrar dene"; oyun `finished` olsa da `rewardsDistributed: false` kalır ve tekrar denenebilir.
- Hiç kart kazanmayan oyuncu (tüm koşullar düştü, `participation` pasif yapılmışsa): S15'te "Bu gece kart çıkmadı, ama {xp} XP kazandın".

## 8. Test Senaryoları
| # | Senaryo | Beklenen |
|---|---------|----------|
| T-CR-01 | Vampir hiç oy almadan kazandı | `sneaky_vampire` + `win_as_vampire` + `participation` |
| T-CR-02 | Doktor 1 kurtarma, köy kaybetti | `doctor_save` + `participation` |
| T-CR-03 | MVP eşitliği | İki oyuncu da `mvp` kartı |
| T-CR-04 | `lucky_drop` rng < 0.03 | Efsanevi kart verilir |
| T-CR-05 | Aynı kart ikinci kez | `count=2`, yeni doküman oluşmaz |
| T-CR-06 | Setin son kartı kazanıldı | `set_complete` başarımı + bildirim |
| T-CR-07 | XP 450 | level 4, "Meraklı Komşu" |
| T-CR-08 | Oyuncu kendi `user_cards`'ına kart yazmaya çalışır | `permission-denied` |
| T-CR-09 | Köy Delisi oylamayla elendi | `jester_win` + `participation`, +50 XP; diğerleri `win_as_*` almaz |
| T-CR-10 | Habercinin hedefi vampir | `herald_hit` |
| T-CR-11 | Vampir Lordu sorgulandı, vampirler kazandı | `lord_fooled_seer` + `win_as_vampire` |
