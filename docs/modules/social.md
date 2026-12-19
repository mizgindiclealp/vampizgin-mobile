# Modül: Profil, Sosyal, Bildirimler ve Ayarlar (social)

## 1. Amaç ve Kapsam
Oyuncunun kimliği ve ilerlemesi (profil, geçmiş, liderlik), arkadaşlık, şikâyet, uygulama içi bildirimler ve kişisel ayarlar.

**Gereksinimler:** FR-SOCIAL-01 … 07, FR-NOTIF-01 … 04, FR-SET-01 … 05

## 2. Veri Modelleri
`users`, `user_stats`, `games` (geçmiş), `friendships`, `notifications`, `reports`, `seasons`.

## 3. Ekranlar
| ID | Ekran | Davranış |
|----|-------|----------|
| S18 | Profil | Avatar, ad, unvan, seviye çubuğu, istatistik kartları (oyun, galibiyet, oran, MVP), rol bazlı galibiyet grafiği, vitrin kartı, başarım rozetleri. Başkasının profilinde: "Arkadaş ekle", "Şikâyet et". |
| S19 | Profil Düzenle | Görünen ad, biyografi, avatar. Kaydet → `users` + `user_stats` (displayName/avatar eşitleme). |
| S20 | Oyun Geçmişi | `games where playerIds array-contains me && status=='finished' orderBy finishedAt desc`, sayfalı (20). Satır: tarih, rolüm, sonuç (kazandı/kaybetti rozeti), kazanılan kart sayısı. |
| S21 | Oyun Geçmişi Detay | Oyuncular + rolleri, olay zaman çizelgesi (`events`), MVP. |
| S22 | Liderlik Tablosu | Sekmeler: "Sezon" (`seasonXp`), "Tüm Zamanlar" (`xp`), "Galibiyet" (`wins`). İlk 50 + "Sen: #n". İlk 3 için altın/gümüş/bronz çerçeve. |
| S23 | Arkadaşlar | Arama (username prefix), gelen istekler, arkadaş listesi, "Odaya davet et" (açık odam varsa). |
| S24 | Bildirimler | Liste (en yeni üstte), türe göre ikon, dokununca ilgili ekrana git, "Tümünü okundu say", kaydırarak sil. |
| S25 | Ayarlar | Tema, ses, titreşim, şifre değiştir, "Nasıl Oynanır", "Hakkında", çıkış. |

## 4. İş Kuralları
1. Arkadaşlık kimliği `{küçükUid}_{büyükUid}`; tekrar istek gönderilemez.
2. Kabul/ret yalnızca isteği alan kişi tarafından yapılır.
3. Arkadaşlık isteği ve oda daveti, alıcının `notifications` koleksiyonuna yazılır.
4. Şikâyet formu: neden (zorunlu, liste), açıklama (10–500 karakter), varsa ilgili oyun. Aynı kullanıcıyı 24 saat içinde tekrar şikâyet etme engellenir (istemci).
5. Ayarlar hem `shared_preferences` (anında uygulama) hem `users.settings` (cihazlar arası) içine yazılır.
6. Şifre değiştirme için mevcut şifre ile `reauthenticateWithCredential` gerekir.
7. Okunmamış bildirim sayısı `notifications where isRead == false` sayısıdır (`count()` sorgusu).

### 4.1 Uygulama notları (P-013)
- Rol bazlı galibiyet grafiği `fl_chart` yerine yatay çubuklarla (LinearProgressIndicator) çizildi – ek paket yok.
- Ayarlar yalnızca `users.settings` içinde tutulur (shared_preferences kullanılmadı); tema `app.dart`'ta kullanıcının ayarından anında uygulanır.
- Sezon liderliği `seasonXp` alanına göre sıralanır (sezon bitince sıfırlanır – prompts/10); `seasonId` filtresi kullanılmadı.
- Arkadaşlık kontrolü için kural güncellendi: taraflar `{uidA}_{uidB}` dokümanını henüz yokken de okuyabilir.

## 5. Yetkilendirme
- Profil ve istatistikler: giriş yapmış herkes okur.
- Bildirimler: yalnızca sahibi okur/günceller/siler.
- Şikâyet: `report.create` (spectator hariç).
- Arkadaşlık: yalnızca taraflar okur/günceller.

## 6. Boş Durumlar
- Geçmiş yok: "Henüz bir gece geçirmedin 🌙"
- Arkadaş yok: "Köy kalabalık ama senin arkadaşın yok… henüz!"
- Bildirim yok: "Sessiz bir gece. Yeni bildirim yok."

## 7. Test Senaryoları
| # | Senaryo | Beklenen |
|---|---------|----------|
| T-SO-01 | Profil düzenle | Ad hem profilde hem liderlikte güncellenir |
| T-SO-02 | Arkadaşlık isteği gönder/kabul | İki tarafta da listede |
| T-SO-03 | Aynı kişiye tekrar istek | Engellenir |
| T-SO-04 | Bildirime dokun (new_card) | Kart detayına gider, okundu olur |
| T-SO-05 | Şikâyet gönder | `reports` `open` durumunda oluşur |
| T-SO-06 | Tema değiştir | Anında uygulanır, yeniden açılınca korunur |
| T-SO-07 | Liderlik tablosu sezon sekmesi | `seasonXp` sırasına göre |
