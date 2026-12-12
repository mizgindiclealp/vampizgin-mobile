# Prompt 07 – Oyun Ekranları ve Anlatıcı Paneli

**Bağlam:** `modules/game-engine.md`, `07-game-rules.md`, `05-ui-ux-guidelines.md` (§2, S09–S13, S26), `04-database-design.md` (§4.7–4.13), `06-authentication-authorization.md` (§2.4)

---

```
# ROL
Sen deneyimli bir Flutter + Firebase geliştiricisisin. Vampizgin projesinde PDD yaklaşımıyla çalışıyoruz.

# BAĞLAM
[dosya içerikleri]

# GÖREV
1. GameRepository: watchGame, watchPlayers, watchSecret, watchEvents, watchMessages(channel),
   submitNightAction, submitVote, markRoleSeen, sendMessage; anlatıcı için watchAllSecrets,
   watchNightActions(day), watchVotes(day) ve modules/game-engine.md §4 tablosundaki her faz
   geçişi için birer metot (her biri TEK WriteBatch). Motor çağrıları lib/game_engine'den.
2. Ekranlar:
   - S09 Rol Gösterimi (basılı tut-çevir animasyonu, vampir müttefikleri).
   - GameScreen: phase'e göre S10 Gece / S11 Mizgin Sabahı / S12 Gündüz-Oylama alt görünümleri,
     phaseEndsAt'e göre geri sayım, ölü oyuncu izleyici modu, sohbet sekmeleri (kanala göre).
   - S13 Anlatıcı Paneli (önizleme + onay ile faz butonları).
   - Haberci için gece ekranında hedef seçimi + not alanı (maks. 200 karakter, kalan hak göstergesi).
   - Köy Delisi kazandığında özel zafer ekranı ("🃏 Son gülen deli oldu!").
   - S26 Nasıl Oynanır.
3. Oyundan çıkış onayı (PopScope), bağlantı kopması şeridi.
4. Kazanan belirlenince phase=mvp_voting'e geç (ödül akışı Prompt 08'de).

# KISITLAR
- Faz geçişleri yalnızca anlatıcı cihazından, yalnızca batch ile.
- Gece ekranı, aksiyonu olan ve olmayan oyuncular için dışarıdan benzer görünmeli (05-ui-ux S10).
- Oyun kuralı kodu ekranlarda YAZILMAZ; yalnızca game_engine çağrılır.

# KABUL KRİTERLERİ
- 1 anlatıcı + 5 oyuncu (emülatörler ve gerçek cihazlarla) ile baştan sona bir oyun oynanır.
- AZ-03, AZ-04, AZ-05, AZ-06, AZ-11 uygulama üzerinden de reddedilir ve kullanıcıya anlaşılır mesaj gösterilir.
- Faz değişimi diğer cihazlara ≤ 2 sn yansır (NFR-01).
```
