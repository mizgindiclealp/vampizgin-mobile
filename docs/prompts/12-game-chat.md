# Prompt 12 – Oyun İçi Sohbet (uzaktan oynama)

**Bağlam:** `02-functional-requirements.md` (FR-GAME-10, 11, 17), `04-database-design.md` (games/{id}/messages), `06-authentication-authorization.md` (AZ-06), `modules/game-engine.md` §5, mevcut `widgets/vampire_chat.dart`

**Neden:** Oyun mekaniği tamamen çevrimiçi olduğu hâlde gündüz tartışması yalnızca yüz yüze ya da sesli aramayla yapılabiliyordu. Uygulama içi sohbet ile oyun farklı yerlerdeki oyuncularla da oynanabilir.

---

```
# ROL
Sen deneyimli bir Flutter + Firebase geliştiricisisin. Vampizgin projesinde PDD yaklaşımıyla çalışıyoruz.

# BAĞLAM
[dosya içerikleri]

# GÖREV
1. Vampir fısıltısını genel bir sohbet bileşenine dönüştür; üç kanal:
   - 💬 Köy Meydanı (public): canlılar sabah, gündüz ve oylamada yazar; tüm oyuncular okur.
   - 🦇 Vampir Fısıltısı (vampire): canlı vampirler yalnızca gece yazar (oda ayarı açıksa).
   - 👻 Ölüler Mezarlığı (dead): elenenler kendi aralarında konuşur; canlılar göremez.
2. Kanal kurallarını saf bir sınıfa (ChatRules) çıkar; arayüz yalnızca okunabilen kanalları gösterir.
3. Kanal düğmeleri AppBar'da, okunmamış mesaj rozetiyle (alttaki oy/aksiyon butonlarını kapatmasın).
4. Anlatıcı panelinde tüm kanalları salt okunur göster (anlatıcı tarafsızdır).
5. Backend: firestore.rules'taki mevcut kanal kurallarını koru; public ve dead için kural testleri ekle.

# KISITLAR
- Mesaj en fazla 300 karakter; oyun bitince yazma kapanır.
- Yeni koleksiyon/indeks yok (messages(channel, createdAt) indeksi mevcut).

# KABUL KRİTERLERİ
- ChatRules birim testleri ve iki yeni kural testi geçer.
- İki emülatörde: gündüz köy meydanında yazışma, elenen oyuncunun mezarlığa yazması, canlının mezarlığı görmemesi.
```
