# Prompt'lar Nasıl Kullanılır?

Bu klasördeki her dosya, yapay zekâya (Claude, ChatGPT, Copilot, Cursor vb.) verilecek **hazır bir prompt**tur. Prompt'lar sırayla uygulanır; her biri bir öncekinin üzerine inşa edilir.

## 1. Sıra

| # | Dosya | Çıktı |
|---|-------|-------|
| 01 | `01-project-setup.md` | Flutter projesi, paketler, klasör yapısı, tema, router iskeleti, Firebase bağlantısı |
| 02 | `02-models-and-database.md` | Tüm freezed modeller, koleksiyon sabitleri, servis + repository iskeletleri, seed |
| 03 | `03-security-rules.md` | `firestore.rules` son hâli + kural testleri |
| 04 | `04-auth.md` | S01–S04, auth repository, router guard, yetki provider'ları |
| 05 | `05-game-engine-core.md` | `lib/game_engine/` saf Dart + birim testleri |
| 06 | `06-room-lobby.md` | S05–S08 |
| 07 | `07-game-screens.md` | S09–S13, S26 ve anlatıcı faz geçişleri |
| 08 | `08-card-rewards.md` | S14–S17, RewardCalculator, ödül dağıtımı |
| 09 | `09-social.md` | S18–S25 |
| 10 | `10-admin.md` | S27–S32 |
| 11 | `11-testing.md` | Widget/entegrasyon testleri, test raporu |
| 12 | `12-game-chat.md` | Oyun içi sohbet: köy meydanı, vampir fısıltısı, ölüler (uzaktan oynama) |

## 2. Her Prompt'ta Bağlam Olarak Verilecek Dosyalar

Her prompt'un başında "Bağlam" bölümü vardır. Yapay zekâya **o dosyaların içeriği de eklenmelidir** (dosya ekleme veya kopyala-yapıştır). Her zaman eklenenler:
- `docs/01-project-overview.md`
- `docs/03-technical-architecture.md`

## 3. Standart Prompt Şablonu

```
# ROL
Sen deneyimli bir Flutter + Firebase geliştiricisisin. Vampizgin projesinde
PDD (Prompt Driven Development) yaklaşımıyla çalışıyoruz.

# BAĞLAM
<ekli dokümanlar>

# GÖREV
<ne yapılacak>

# KISITLAR
- 03-technical-architecture.md'deki katman ve kodlama kurallarına uy.
- Dokümanda olmayan alan, koleksiyon veya paket ekleme. Gerekli görürsen ÖNCE öner, kod yazma.
- Belirsiz bir nokta varsa varsayım yapma, soru sor.
- Her fonksiyonun üstüne ilgili gereksinim kimliğini yorum olarak yaz (// FR-XXX-NN).

# ÇIKTI
- Oluşturulan/değişen dosyaların tam yolu ve tam içeriği.
- Sonunda: yapılan varsayımlar ve dokümanda güncellenmesi gereken yerler listesi.

# KABUL KRİTERLERİ
<maddeler>
```

## 4. Çalışma Döngüsü

1. Prompt'u bağlam dosyalarıyla birlikte ver.
2. Çıktıyı **oku ve incele** (körü körüne kopyalama).
3. `flutter analyze` ve `flutter test` çalıştır.
4. Kabul kriterlerini tek tek kontrol et.
5. Sorun varsa düzeltme prompt'u ver (aynı oturumda) ve bunu da kaydet.
6. Yapay zekâ dokümanda olmayan bir değişiklik önerdiyse: önce dokümanı güncelle, sonra kodu.
7. `docs/prompt-log.md` dosyasına kayıt ekle.
8. Commit: `feat(<modül>): <özet> (prompts/<dosya>.md)`.
