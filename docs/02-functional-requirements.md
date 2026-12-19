# 02 – Fonksiyonel Gereksinimler

> Her gereksinimin benzersiz bir kimliği vardır (`FR-XXX-NN`). Prompt'larda, kod yorumlarında ve testlerde bu kimlikler referans verilir. Böylece gereksinim → prompt → kod → test izlenebilirliği sağlanır.
> Öncelik: **M** = Must (zorunlu), **S** = Should (önemli), **C** = Could (zaman kalırsa).

## 1. Kimlik Doğrulama (AUTH)

| ID | Gereksinim | Öncelik |
|----|-----------|---------|
| FR-AUTH-01 | Kullanıcı e-posta, şifre ve kullanıcı adı ile kayıt olabilmelidir. | M |
| FR-AUTH-02 | Kullanıcı adı benzersiz olmalı; 3–20 karakter, harf/rakam/alt çizgi içermelidir. | M |
| FR-AUTH-03 | Kullanıcı e-posta ve şifre ile giriş yapabilmelidir. | M |
| FR-AUTH-04 | Kullanıcı çıkış yapabilmelidir. | M |
| FR-AUTH-05 | Oturum uygulama yeniden açıldığında korunmalıdır. | M |
| FR-AUTH-06 | Kullanıcı şifre sıfırlama e-postası isteyebilmelidir. | S |
| FR-AUTH-07 | Yeni kayıt olan kullanıcıya varsayılan olarak `player` rolü atanmalıdır. | M |
| FR-AUTH-08 | Askıya alınmış (`suspended`) kullanıcı giriş yaptığında bilgilendirme ekranı görmeli, oyun özelliklerini kullanamamalıdır. | M |

## 2. Oda ve Lobi (ROOM)

| ID | Gereksinim | Öncelik |
|----|-----------|---------|
| FR-ROOM-01 | Oyuncu yeni bir oda oluşturabilmeli ve odanın anlatıcısı olmalıdır. | M |
| FR-ROOM-02 | Oda oluşturulduğunda 6 haneli benzersiz bir katılım kodu üretilmelidir. | M |
| FR-ROOM-03 | Anlatıcı oda ayarlarını (maks. oyuncu, özel roller, faz süreleri, ölümde rol açıklama, herkese açık/özel) belirleyebilmelidir. | M |
| FR-ROOM-04 | Oyuncu oda koduyla odaya katılabilmelidir. | M |
| FR-ROOM-05 | Lobide katılan oyuncular gerçek zamanlı listelenmelidir. | M |
| FR-ROOM-06 | Oyuncu "Hazırım" durumunu değiştirebilmelidir. | S |
| FR-ROOM-07 | Anlatıcı bir oyuncuyu odadan çıkarabilmelidir. | S |
| FR-ROOM-08 | Anlatıcı en az 5 oyuncu olduğunda oyunu başlatabilmelidir. | M |
| FR-ROOM-09 | Oyun bitince aynı oda ile yeni oyun başlatılabilmelidir. | S |
| FR-ROOM-10 | Oda kodu QR kod olarak gösterilebilmelidir. | C |

## 3. Oyun Motoru (GAME)

Kuralların ayrıntısı: `07-game-rules.md`

| ID | Gereksinim | Öncelik |
|----|-----------|---------|
| FR-GAME-01 | Oyun başladığında roller rastgele dağıtılmalı; her oyuncu yalnızca kendi rolünü görebilmelidir. | M |
| FR-GAME-02 | Vampirler diğer vampirleri görebilmelidir. | M |
| FR-GAME-03 | Gece fazında gece aksiyonu olan oyuncular aksiyon gönderebilmelidir. | M |
| FR-GAME-04 | Anlatıcı geceyi çözümleyebilmeli; sonuç kurallara göre hesaplanmalıdır. | M |
| FR-GAME-05 | Sabah fazında Mizgin duyurusu tüm oyunculara gösterilmelidir. | M |
| FR-GAME-06 | Gündüz fazında geri sayım sayacı gösterilmelidir. | M |
| FR-GAME-07 | Oylama fazında canlı oyuncular oy verebilmeli; sonuç kurallara göre hesaplanmalıdır. | M |
| FR-GAME-08 | Ölen oyuncular izleyici moduna geçmeli; oy ve aksiyon gönderememelidir. | M |
| FR-GAME-09 | Her ölümden sonra kazanma koşulu kontrol edilmelidir. | M |
| FR-GAME-10 | Vampirlerin gece boyunca kendi aralarında gizli sohbet edebilmesi sağlanmalıdır. | S |
| FR-GAME-11 | Gündüz fazında genel sohbet sağlanmalıdır (uzaktan oynamayı mümkün kılar). | S |
| FR-GAME-12 | Anlatıcı oyunu duraklatabilmeli ve iptal edebilmelidir. | S |
| FR-GAME-13 | Oyundaki tüm olaylar (`game_events`) kronolojik olarak kaydedilmelidir. | M |
| FR-GAME-14 | Köy Delisi gündüz oylamasıyla elenirse oyun hemen bitmeli ve Köy Delisi tek başına kazanmalıdır. | M |
| FR-GAME-15 | Haberci oyun boyunca bir kez, bir oyuncu seçip not yazabilmeli; not ertesi sabah yazarı gizli olarak Mizgin gazetesinde yayımlanmalıdır. | M |
| FR-GAME-16 | Vampir Lordu Gözcü ve Sarhoş Köylü sorgularında "Köy" takımında görünmelidir. | M |
| FR-GAME-17 | Elenen oyuncular kendi aralarında sohbet edebilmeli; canlı oyuncular bu sohbeti görememelidir. | C |

## 4. Oyun Sonu ve Ödüller (REWARD)

| ID | Gereksinim | Öncelik |
|----|-----------|---------|
| FR-REWARD-01 | Oyun sonunda tüm roller ve kazanan takım gösterilmelidir. | M |
| FR-REWARD-02 | Oyuncular MVP oylaması yapabilmelidir. | M |
| FR-REWARD-03 | XP kurallara göre dağıtılmalı ve seviye/unvan güncellenmelidir. | M |
| FR-REWARD-04 | Ödül kartları `awardRule` koşullarına göre dağıtılmalıdır. | M |
| FR-REWARD-05 | Yeni kazanılan kartlar kart açma animasyonuyla gösterilmelidir. | S |
| FR-REWARD-06 | Kullanıcı istatistikleri (oyun sayısı, galibiyet, rol bazlı galibiyet) güncellenmelidir. | M |
| FR-REWARD-07 | Başarım koşulları kontrol edilmeli, yeni başarımlar bildirilmelidir. | S |

## 5. Kart Koleksiyonu (CARD)

| ID | Gereksinim | Öncelik |
|----|-----------|---------|
| FR-CARD-01 | Oyuncu sahip olduğu kartları albüm görünümünde görebilmelidir. | M |
| FR-CARD-02 | Sahip olunmayan kartlar silüet (kilitli) olarak gösterilmelidir. | M |
| FR-CARD-03 | Kartlar sete ve nadirliğe göre filtrelenebilmelidir. | M |
| FR-CARD-04 | Kart detay ekranında kartın hikâyesi, nadirliği, kazanma koşulu ve kaç adet sahip olunduğu gösterilmelidir. | M |
| FR-CARD-05 | Oyuncu bir kartı profilinde "vitrin kartı" olarak seçebilmelidir. | C |

## 6. Profil ve Sosyal (SOCIAL)

| ID | Gereksinim | Öncelik |
|----|-----------|---------|
| FR-SOCIAL-01 | Oyuncu profilini (avatar, biyografi) güncelleyebilmelidir. | M |
| FR-SOCIAL-02 | Profilde seviye, unvan, XP, istatistikler ve vitrin kartı gösterilmelidir. | M |
| FR-SOCIAL-03 | Oyuncu geçmiş oyunlarını listeleyebilmeli ve detayını görebilmelidir. | M |
| FR-SOCIAL-04 | Liderlik tablosu (sezonluk XP ve galibiyet) gösterilmelidir. | M |
| FR-SOCIAL-05 | Oyuncu kullanıcı adına göre arkadaş arayıp arkadaşlık isteği gönderebilmelidir. | S |
| FR-SOCIAL-06 | Oyuncu arkadaşlık isteğini kabul/ret edebilmelidir. | S |
| FR-SOCIAL-07 | Oyuncu başka bir kullanıcıyı şikâyet edebilmelidir. | M |

## 7. Bildirimler (NOTIF)

| ID | Gereksinim | Öncelik |
|----|-----------|---------|
| FR-NOTIF-01 | Uygulama içi bildirimler listelenmelidir (arkadaşlık isteği, yeni kart, başarım, oda daveti, moderasyon). | M |
| FR-NOTIF-02 | Bildirimler okundu olarak işaretlenebilmelidir. | M |
| FR-NOTIF-03 | Okunmamış bildirim sayısı ana ekranda rozet olarak gösterilmelidir. | S |
| FR-NOTIF-04 | Oyuncu arkadaşını odaya davet edebilmelidir. | C |

## 8. Yönetim (ADMIN)

| ID | Gereksinim | Rol | Öncelik |
|----|-----------|-----|---------|
| FR-ADMIN-01 | Kullanıcıları listeleme, arama, filtreleme | admin | M |
| FR-ADMIN-02 | Kullanıcının sistem rolünü değiştirme | admin | M |
| FR-ADMIN-03 | Rol–yetki matrisini görüntüleme ve güncelleme | admin | S |
| FR-ADMIN-04 | Kart oluşturma, güncelleme, pasifleştirme (CRUD) | designer, admin | M |
| FR-ADMIN-05 | Kart seti oluşturma, güncelleme | designer, admin | M |
| FR-ADMIN-06 | Karakter rolü (game role) oluşturma/güncelleme/pasifleştirme | designer, admin | M |
| FR-ADMIN-07 | Başarım tanımlarını yönetme | designer, admin | S |
| FR-ADMIN-08 | Şikâyetleri listeleme, inceleme, sonuçlandırma | moderator, admin | M |
| FR-ADMIN-09 | Kullanıcıyı uyarma / askıya alma / askıyı kaldırma | moderator, admin | M |
| FR-ADMIN-10 | İstatistik ekranı: toplam kullanıcı, oyun sayısı, takım kazanma oranları, en çok kazanılan kartlar | admin | M |
| FR-ADMIN-11 | Sezon başlatma/bitirme | admin | S |

## 9. Ayarlar (SET)

| ID | Gereksinim | Öncelik |
|----|-----------|---------|
| FR-SET-01 | Tema (koyu varsayılan / açık) seçimi | S |
| FR-SET-02 | Ses efektleri aç/kapa | S |
| FR-SET-03 | Titreşim aç/kapa | C |
| FR-SET-04 | Şifre değiştirme | S |
| FR-SET-05 | Hesap silme talebi | C |

## 10. Fonksiyonel Olmayan Gereksinimler (NFR)

| ID | Gereksinim |
|----|-----------|
| NFR-01 | Oyun içi durum değişiklikleri tüm oyunculara 2 saniye içinde yansımalıdır (Firestore gerçek zamanlı dinleyiciler). |
| NFR-02 | Tüm yetkilendirme kuralları Firestore Security Rules ile backend'de uygulanmalıdır. |
| NFR-03 | Her veri ekranında Loading, Error ve Empty durumları ele alınmalıdır. |
| NFR-04 | Uygulama 5" telefondan 7" tablete kadar düzgün görünmelidir. |
| NFR-05 | Uygulama Türkçe arayüze sahip olmalıdır. |
| NFR-06 | Oyun motoru kuralları saf Dart fonksiyonlarıyla yazılmalı ve birim testleriyle doğrulanmalıdır. |
