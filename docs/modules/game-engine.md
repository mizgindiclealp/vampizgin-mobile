# Modül: Oyun Motoru (game-engine)

## 1. Amaç ve Kapsam
Rol dağıtımından oyun sonuna kadar tüm oyun akışı: rol gösterimi, gece aksiyonları, gece çözümleme, Mizgin duyuruları, gündüz, oylama, kazanma kontrolü. Kuralların tek kaynağı **`07-game-rules.md`**dir.

**Gereksinimler:** FR-GAME-01 … FR-GAME-16

## 2. İki Katman
| Katman | Konum | Sorumluluk |
|--------|-------|------------|
| **Saf motor** | `lib/game_engine/` | Kurallar. Flutter/Firebase importu yok. Girdi → çıktı. %100 birim testli. |
| **Uygulama katmanı** | `repositories/game_repository.dart`, `providers/game_*` | Firestore'dan oku, motoru çağır, sonucu batch ile yaz. |

### 2.1 Saf Motor API'si

> **Uygulanan hâl (P-009):** `lib/game_engine/` – `engine_models.dart` (Side, ActionKind, Winner, RoleDef, Assignment, EnginePlayer, NightAction, NightResult, VoteResult), `role_distributor.dart`, `night_resolver.dart`, `vote_resolver.dart` (+ `HunterRule`, `resolveMvp`), `win_checker.dart`, `mizgin_narrator.dart`, `reward_calculator.dart`, `level_calculator.dart`. Barrel: `game_engine.dart`.
> Motor enum'ları Firestore modellerindeki enum'lardan (Team, NightActionType…) bilerek ayrı tutuldu; dönüşüm repository'de yapılır. Vampir oyu eşitliğinde `NightResult.tieCandidates` döner, anlatıcı seçince `narratorChoice` ile tekrar çözümlenir.

Aşağıdaki taslak ilk tasarımdır:
```dart
class RoleDistributor {
  /// FR-GAME-01. Fisher–Yates ile karıştırır. Random dışarıdan verilir (test edilebilirlik).
  Map<String, AssignedRole> distribute(List<String> playerIds, GameSettings s,
      List<GameRoleDef> roles, Random rng);
}

class NightResolver {
  /// FR-GAME-04. 07-game-rules §4.3 sırasıyla.
  NightResult resolve(GameState state, List<NightAction> actions, Map<String, SecretState> secrets, Random rng);
}
// NightResult: victimId?, savedId?, hunterPendingId?, privateResults: Map<uid, PrivateResult>, doctorUpdates

class VoteResolver {
  /// FR-GAME-07. Muhtar ağırlığı, eşitlikte eleme yok.
  VoteResult resolve(List<Vote> votes, Map<String, int> weights, List<String> aliveIds);
}

class WinChecker {
  /// FR-GAME-09, FR-GAME-14. 07-game-rules §5 sırasıyla. jesterVotedOut önce kontrol edilir.
  Winner? check(List<String> aliveIds, Map<String, Team> teams, {String? votedOutId});
}
// Winner: village | vampire | jester

class MizginNarrator {
  /// FR-GAME-05. Şablon seçer, {isim} yerleştirir.
  String morningText(NightResult r, Map<String, String> names, Random rng);
  String voteText(VoteResult r, Map<String, String> names, Random rng);
  /// FR-GAME-15. "Okur İhbarı" kutusu.
  String heraldText(String note, String targetName);
}

class RewardCalculator { ... } // bkz. card-rewards.md
```

## 3. Ekranlar
| ID | Ekran | Ana veri akışı |
|----|-------|----------------|
| S09 | Rol Gösterimi | `watchSecret(gameId, myUid)`, `game_roles`; "Gördüm" → `players/{me}.hasSeenRole = true` |
| S10 | Gece | `watchGame`, `watchPlayers`, `watchSecret`; aksiyon → `night_actions/{day}_{me}`; vampir sohbeti `messages` (channel: vampire) |
| S11 | Mizgin Sabahı | `watchEvents` (son `mizgin` ve varsa `herald_note` olayı); Avcı ise hedef seçimi → `night_actions` (`hunter_shot`) |
| S12 | Gündüz & Oylama | `watchGame` (faz, `phaseEndsAt`), `watchPlayers`; oy → `votes/{day}_{me}` |
| S13 | Anlatıcı Paneli | Tüm `secrets`, `night_actions`, `votes` dinlenir; faz butonları |
| S26 | Nasıl Oynanır | Statik içerik + aktif `game_roles` listesi |

`GameScreen` (S10–S12) tek rota üzerinde `game.phase` değerine göre alt görünümü değiştirir. Ölü oyuncular aynı ekranları "izleyici" modunda görür (aksiyon/oy kontrolleri gizli, ölüler sohbeti açık).

## 4. Anlatıcı Faz Geçişleri (tek batch her biri)
| Buton | Ön koşul | Yazılanlar |
|-------|----------|-----------|
| Geceyi Başlat | `role_reveal`, herkes gördü (veya zorla) | game: `phase=night`, `phaseEndsAt` · event |
| Geceyi Çöz | `night` | `NightResolver` → players (ölüm), game (`aliveIds`, `phase=morning`), secrets (`privateResults`, doktor alanları), events (`mizgin`) · `WinChecker` → kazanan varsa `finished`'e geç |
| Gündüzü Başlat | `morning`, bekleyen Avcı atışı yoksa | game: `phase=day`, `phaseEndsAt` |
| Oylamayı Başlat | `day` | game: `phase=voting`, `phaseEndsAt` |
| Oylamayı Bitir | `voting` | `VoteResolver` → players, game, events (`vote_result`), Avcı varsa bekle · `WinChecker` · yoksa `dayNumber+1`, `phase=night` |
| Duraklat / Devam | herhangi | game: `status=paused/active` |
| Oyunu İptal Et | herhangi (onaylı) | game: `status=abandoned`; room: `status=open` |

Anlatıcı panelinde her çözüm butonu önce **önizleme** gösterir ("Ayşe ölecek, Doktor Ali'yi korudu"), anlatıcı onaylayınca yazar.

### 4.1 Uygulama notları (P-011)
- Faz geçişleri `lib/repositories/narrator_repository.dart` içinde; her biri tek batch. Gece/oylama çözümü **önizleme → onay** akışıyla yapılır (`previewNight` / `commitNight`, `previewVotes` / `commitVotes`).
- Oylama çözüldükten sonra faz `voting` kalır; "çözüldü" bilgisi o günün `vote_result` olayından anlaşılır. Anlatıcı "Yeni Geceyi Başlat" ile `dayNumber+1` gecesine geçer.
- **Avcı:** Ölü oyuncu uygulamadan hamle yapamadığı için (kurallar ölülerin yazmasına izin vermez), Avcı hedefini sesli söyler ve anlatıcı panelden uygular (`applyHunterShot`). Avcı atışı yapılmadan sonraki faza geçilemez.
- Ödüller için gerekli özet veriler olaylara yazılır: `mizgin.data` (victimId, savedId, doctorIds, seerHits), `herald_note.data.targetIsVampire`, `hunter_shot.data.targetIsVampire`; `secrets.wasInspectedBySeer`, `players.receivedVotesTotal`.
- Kazanan belli olunca faz `mvp_voting` olur, tüm roller `players.revealedRoleId` ile açıklanır (MVP ve ödüller: prompts/08).
- Test botları için anlatıcı panelinde "Botlar gece hamlesini yapsın / oy versin" (yalnız admin).

## 5. Zamanlayıcılar
- `phaseEndsAt = serverTimestamp + süre`. İstemci `phaseEndsAt - now` ile sayaç gösterir.
- Süre dolunca istemci giriş kontrollerini kilitler; faz geçişi yine anlatıcının butonuyla olur (otomatik ilerleme: oda ayarı `autoAdvance`, opsiyonel, C önceliği).

## 6. Yetkilendirme
`06-authentication-authorization.md` §2.4. Özetle: yalnızca anlatıcı `games`, `players`, `secrets`, `events` yazar; oyuncu yalnızca kendi aksiyonunu/oyunu doğru fazda ve canlıyken yazar; `secrets` yalnızca sahibine ve anlatıcıya okunur.

## 7. Hata ve Kenar Durumları
- `07-game-rules.md` §9 tablosu uygulanır.
- Anlatıcının yazma işlemi başarısız olursa batch hiç uygulanmaz; panelde "Tekrar dene" gösterilir (yarım faz geçişi olmaz).
- Oyuncunun aksiyon yazması `permission-denied` dönerse (faz değişmiş): "Bu faz sona erdi" mesajı.

## 8. Diğer Modüllerle İlişki
- **room-lobby:** oyunu başlatır, oyun bitince odayı açar.
- **card-rewards:** `finished` olduğunda MVP ve ödül akışı başlar.

## 9. Test Senaryoları (birim – `test/game_engine/`)
| # | Senaryo | Beklenen |
|---|---------|----------|
| T-GE-01 | 8 oyuncu, ayar: doktor+gözcü | 2 vampir, 1 doktor, 1 gözcü, 4 köylü; her oyuncuya tek rol |
| T-GE-02 | Aynı seed ile dağıtım | Aynı sonuç (deterministik) |
| T-GE-03 | Vampir A'yı ısırır, doktor A'yı korur | Kimse ölmez, `savedId=A` |
| T-GE-04 | Vampir A'yı ısırır, doktor B'yi korur | A ölür |
| T-GE-05 | İki vampir farklı hedef, eşit | Anlatıcı seçimi gerekir (`needsNarratorDecision`) |
| T-GE-06 | Doktor aynı kişiyi üst üste korur | Koruma geçersiz |
| T-GE-07 | Sarhoş Köylü vampiri sorgular (rng sabit) | %50 kurala göre yanlış/ doğru sonuç |
| T-GE-08 | Oylama 3-3 eşit | Kimse elenmez |
| T-GE-09 | Muhtar oyu | 2 sayılır |
| T-GE-10 | 2 vampir, 2 köylü kaldı | Vampirler kazanır |
| T-GE-11 | Son vampir elendi | Köy kazanır |
| T-GE-12 | Avcı oylamayla elenir ve vampiri vurur | İki ölüm, kazanma kontrolü sonra |
| T-GE-13 | Mezar Kazıcı, ölü yokken | Aksiyon atlanır |
| T-GE-14 | Mizgin metni | `{isim}` doğru yerleştirilir, boş şablon kalmaz |
| T-GE-15 | Köy Delisi oylamayla elenir | Oyun biter, kazanan `jester` |
| T-GE-16 | Köy Delisi ve oyuncu X oylamada eşit | Kimse elenmez, oyun devam eder |
| T-GE-17 | Son vampir elenir, Köy Delisi hayatta | Köy kazanır |
| T-GE-18 | Vampirler Köy Delisini ısırır | Köy Delisi ölür, oyun devam eder |
| T-GE-19 | 2 vampir, 1 köylü + 1 Köy Delisi hayatta | Vampirler kazanır (2 ≥ 2) |
| T-GE-20 | Gözcü Vampir Lordunu sorgular | Sonuç `village`; secrets.wasInspectedBySeer = true |
| T-GE-21 | Mezar Kazıcı ölü Vampir Lordunu kazar | Gerçek rol: Vampir Lordu |
| T-GE-22 | Haberci not yazar | Sabah `herald_note` olayı; yazar bilgisi olayda yok; hakkı 0 |
| T-GE-23 | Haberci hakkı bitmişken tekrar yazar | Aksiyon reddedilir |
| T-GE-24 | Haberci not yazdığı gece ısırılır | Not yine yayımlanır |
| T-GE-25 | 10 oyuncu, Vampir Lordu seçili | Vampir sayısı 2, biri Vampir Lordu |
