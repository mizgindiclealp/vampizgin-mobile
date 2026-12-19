# Modül: Oda ve Lobi (room-lobby)

## 1. Amaç ve Kapsam
Oyuncuların ana sayfadan oda kurması veya koda göre odaya katılması, lobide toplanması ve anlatıcının oyunu başlatması.

**Gereksinimler:** FR-ROOM-01 … FR-ROOM-10

## 2. Veri Modelleri
- `rooms/{roomId}` (§4.5), `rooms/{roomId}/members/{uid}` (§4.6)
- `games/{gameId}` – oyun başlatıldığında oluşturulur (§4.7)
- `game_roles` – oda ayarlarında seçilebilir roller listesi (§4.4)

## 3. Ekranlar
| ID | Ekran | Davranış |
|----|-------|----------|
| S05 | Ana Sayfa | Kullanıcı özeti, Oda Kur / Odaya Katıl, açık odalar listesi (`isPublic && status=='open'`, en yeni 20), son kazanılan kart. Pull-to-refresh. |
| S06 | Oda Kur | Maks. oyuncu (5–16 slider), özel rol seçimi (aktif `game_roles`'tan chip listesi, oyuncu sayısına göre öneri), faz süreleri, "Ölümde rolü açıkla", "Vampir sohbeti", "Herkese açık". "Odayı Kur" → lobi. |
| S07 | Odaya Katıl | 6 haneli kod girişi (otomatik büyük harf), "Katıl". Açık odalar listesinden de katılınabilir. |
| S08 | Lobi | Kod + QR + paylaş, üye listesi (gerçek zamanlı), hazır durumu, anlatıcı kontrolleri, "Oyunu Başlat". |

## 4. İş Kuralları
1. **Kod üretimi:** `ABCDEFGHJKLMNPQRSTUVWXYZ23456789` (karışan 0/O, 1/I hariç) alfabesinden 6 karakter. `status=='open'` bir odada aynı kod varsa yeniden üretilir.
2. Kullanıcı aynı anda tek bir açık odada üye olabilir. Başka odadaysa "Önce diğer odadan çık" uyarısı.
3. Oda doluysa (`memberCount >= settings.maxPlayers`) katılım reddedilir.
4. Anlatıcı oda üyesi **değildir**; `members` alt koleksiyonuna eklenmez.
5. "Oyunu Başlat" koşulları: üye sayısı ≥ 5, tüm üyeler hazır, seçilen özel rol sayısı + vampir sayısı ≤ oyuncu sayısı.
6. Oyunu başlatma (anlatıcı cihazında, **tek batch**):
   - `RoleDistributor.distribute(players, settings, gameRoles)` (game_engine) çağrılır.
   - `games/{id}` oluşturulur (`phase: 'role_reveal'`, `dayNumber: 1`, `playerIds`, `aliveIds`, `roleCounts`).
   - Her oyuncu için `players/{uid}` ve `secrets/{uid}`.
   - `events`: `game_started`.
   - `rooms/{id}`: `status: 'in_game'`, `currentGameId`.
7. Üyeler `rooms/{id}.currentGameId` değişimini dinler ve otomatik olarak S09'a yönlendirilir; anlatıcı S13'e.
8. Oyun bitince oda `status: 'open'` olur, üyelerin `isReady` değeri sıfırlanır.
9. Anlatıcı lobiden çıkarsa oda `closed` olur ve üyelere "Anlatıcı odayı kapattı" gösterilir.

### 4.1 Uygulama notları (P-010)
- "Kullanıcı aynı anda tek odada" kuralı ilk sürümde zorunlu tutulmadı (collection group sorgusu + ek kural gerektirir); ana sayfada anlatıcının açık odası "Odan açık – Lobiye dön" kartıyla gösterilir.
- Admin anlatıcı lobiye **test botu** ekleyebilir (docs/06 §4.1). Botlar hazır olarak katılır.
- Oyun başlatıldığında `roleCounts` rol anahtarına göre (ör. `{vampire: 2, doctor: 1, villager: 5}`) yazılır.

## 5. Backend İletişimi
`RoomRepository`: `createRoom`, `findOpenRoomByCode`, `joinRoom` (member create + memberCount increment, transaction), `leaveRoom`, `setReady`, `kickMember`, `watchRoom`, `watchMembers`, `watchPublicRooms`, `closeRoom`.
`GameRepository.startGame(room, members, gameRoles)`.

## 6. Yetkilendirme
| İşlem | UI | Backend |
|-------|----|---------|
| Oda kur | `room.create` yoksa buton gizli | rooms create: `hasPerm('room.create')` |
| Katıl | `room.join` yoksa buton gizli | members create: `hasPerm('room.join')`, oda `open` |
| Ayar, at, başlat | Yalnızca anlatıcıya görünür | rooms update / members delete: narrator |

## 7. Hata ve Boş Durumlar
- Kod bulunamadı: "Bu kodla açık bir oda bulunamadı".
- Oda dolu: "Oda dolu".
- Açık oda yok (S05): EmptyView "Şu an açık oda yok. Kendi odanı kur!".
- Bağlantı koptuğunda lobi üstünde "Bağlantı yeniden kuruluyor…" şeridi.

## 8. Diğer Modüllerle İlişki
- **game-engine:** oyunu başlatma ve rol dağıtımı.
- **social:** arkadaşı odaya davet (bildirim).

## 9. Test Senaryoları
| # | Senaryo | Beklenen |
|---|---------|----------|
| T-ROOM-01 | Oda kur | Kod 6 haneli, lobi açılır, anlatıcı etiketi görünür |
| T-ROOM-02 | Geçerli kodla katıl | Üye listesine anında eklenir (diğer cihazda da) |
| T-ROOM-03 | Geçersiz kod | Hata mesajı |
| T-ROOM-04 | 4 oyuncuyla başlat | Buton pasif |
| T-ROOM-05 | Anlatıcı oyuncu atar | Oyuncu ana sayfaya döner, "Odadan çıkarıldın" |
| T-ROOM-06 | 6 oyuncuyla başlat | Her oyuncu rol ekranına, anlatıcı panele geçer |
