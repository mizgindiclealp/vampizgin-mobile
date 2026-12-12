# Prompt 06 – Ana Sayfa, Oda ve Lobi

**Bağlam:** `modules/room-lobby.md`, `07-game-rules.md` (§2), `04-database-design.md` (§4.5–4.7), `05-ui-ux-guidelines.md` (S05–S08)

---

```
# ROL
Sen deneyimli bir Flutter + Firebase geliştiricisisin. Vampizgin projesinde PDD yaklaşımıyla çalışıyoruz.

# BAĞLAM
[dosya içerikleri]

# GÖREV
1. RoomRepository'yi modules/room-lobby.md §5'e göre tamamla (joinRoom transaction ile).
2. Oda kodu üretici (core/utils/room_code.dart) + birim testi.
3. Ekranlar S05, S06, S07, S08 (05-ui-ux §5 davranışları).
4. GameRepository.startGame: §4 madde 6'daki batch. Rol dağıtımı için Prompt 05'te yazılan
   lib/game_engine/role_distributor.dart kullanılır (yeniden yazma).
5. Lobi dinleyicisi: rooms.currentGameId değişince oyuncu → /game/:id/role, anlatıcı → /game/:id/narrator.
6. Anlatıcı lobiden çıkınca odayı kapat; üyelere bilgi ver.

# KISITLAR
- Anlatıcı members alt koleksiyonuna eklenmez.
- Tüm listelerde Loading/Error/Empty durumları.

# KABUL KRİTERLERİ
- İki emülatör/cihazla T-ROOM-01 … 06 senaryoları geçer.
- Başlatma koşulları (≥5 oyuncu, herkes hazır) hem buton durumunda hem repository'de kontrol edilir.
```
