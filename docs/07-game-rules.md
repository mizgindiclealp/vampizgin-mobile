# 07 – Oyun Kuralları ve Oyun Akışı

> Bu doküman oyunun **iş kurallarının tek kaynağıdır**. Oyun motoru, ekranlar ve testler bu dokümana göre geliştirilir. Kural değişirse önce bu dosya güncellenir.

## 1. Temel Kavramlar

| Kavram | Açıklama |
|--------|----------|
| **Oda (Room)** | Oyuncuların toplandığı lobi. 6 haneli bir kodla katılınır. |
| **Oyun (Game)** | Bir odada başlatılan tek bir maç. Bir odada art arda birden fazla oyun oynanabilir. |
| **Anlatıcı (Narrator)** | Odayı kuran kullanıcı. Oynamaz, tüm rolleri görür, fazları ilerletir. |
| **Karakter Rolü (Game Role)** | Oyunda oyuncuya gizlice verilen rol (Vampir, Doktor...). Sistem rolleriyle karıştırılmamalıdır. |
| **Takım** | `village` (Köy), `vampire` (Vampir) veya `neutral` (Tarafsız – yalnızca Köy Delisi). |
| **Faz** | `lobby` → `role_reveal` → `night` → `morning` → `day` → `voting` → (`night`...) → `mvp_voting` → `finished` |
| **Mizgin** | Sabah fazında yayınlanan, gecenin sonucunu hikâyeleştiren duyuru. |

## 2. Oyuncu Sayısı ve Rol Dağılımı

- Minimum **5**, maksimum **16** oyuncu (anlatıcı hariç).
- Vampir sayısı: `floor(oyuncuSayısı / 4)`, en az 1.
- Anlatıcı oda ayarlarında hangi özel rollerin oyunda olacağını seçer; kalan oyuncular **Köylü** olur.

| Oyuncu | Vampir | Önerilen özel roller |
|--------|--------|----------------------|
| 5–7 | 1 | Doktor, Gözcü |
| 8–11 | 2 | Doktor, Gözcü, Avcı, Sarhoş Köylü, Haberci, Köy Delisi |
| 12–16 | 3–4 | Doktor, Gözcü, Avcı, Sarhoş Köylü, Mezar Kazıcı, Muhtar, Haberci, Köy Delisi, Vampir Lordu |

- **Vampir Lordu** seçilirse vampirlerden biri Vampir Lordu olur (vampir sayısı değişmez). En az 10 oyuncu gerekir.
- **Köy Delisi** en az 8 oyuncu ister; oyunda en fazla 1 tane bulunur.

Dağıtım **anlatıcının cihazında** rastgele (Fisher–Yates karıştırma) yapılır ve her oyuncunun rolü yalnızca o oyuncunun okuyabildiği gizli bir dokümana yazılır.

## 3. Karakter Rolleri

| Rol | Takım | Gece Aksiyonu | Kural |
|-----|-------|---------------|-------|
| **Vampir** | vampire | `bite` – kurban seçer | Vampirler birbirini bilir. Birden fazla vampir varsa en çok seçilen hedef geçerlidir; eşitlikte anlatıcı karar verir. |
| **Köylü** | village | – | Gündüz tartışır ve oy verir. |
| **Doktor** | village | `protect` – bir oyuncuyu korur | Aynı oyuncuyu üst üste iki gece koruyamaz. Kendini oyun boyunca 1 kez koruyabilir. |
| **Gözcü** | village | `inspect` – bir oyuncunun takımını öğrenir | Sonuç yalnızca Gözcüye gösterilir. |
| **Avcı** | village | – | Öldüğünde (gece veya oylamayla) hemen bir oyuncuyu yanında götürür. |
| **Sarhoş Köylü** ⭐ | village | `inspect` (Gözcü gibi) | Kendini Gözcü sanır; rol ekranında "Gözcü" yazar. Sonuçları %50 ihtimalle yanlıştır. Oyun sonunda gerçek rolü açıklanır. |
| **Mezar Kazıcı** ⭐ | village | `dig` – ölmüş bir oyuncuyu seçer | Seçtiği ölünün gerçek rolünü öğrenir. Ölü yoksa aksiyon atlanır. |
| **Muhtar** ⭐ | village | – | Kimliği herkese açıktır. Gündüz oylamasında oyu **2** sayılır. |
| **Haberci** ⭐ | village | `herald_note` – bir oyuncu seçer ve not yazar | Oyun boyunca **1 kez** kullanılır. Not (maks. 200 karakter) ertesi sabah Mizgin gazetesinde **"Okur İhbarı"** başlığıyla, yazarı gizli olarak yayımlanır. Not doğru da olabilir blöf de. Seçilen oyuncunun adı notla birlikte görünür. Haberci o gece ölürse not yine yayımlanır ("son mektup"). |
| **Vampir Lordu** ⭐ | vampire | `bite` (vampirlerle birlikte) | Normal vampir gibi davranır ve vampirler onu bilir. **Gözcü ve Sarhoş Köylü sorguladığında "Köy" görünür.** Mezar Kazıcı ise gerçek rolünü öğrenir. |
| **Köy Delisi** ⭐ | neutral | – | Tek amacı **gündüz oylamasıyla elenmek**. Oylamayla elenirse oyun hemen biter ve **Köy Delisi tek başına kazanır**; diğer herkes kaybeder. Gece ısırılarak ölürse kaybeder ve oyun devam eder. Gözcüye "Köy" görünür. Vampirlerin kazanma sayımında köy tarafında sayılır. |

⭐ = Vampizgin'e özgü roller. Yeni roller `game_roles` koleksiyonuna Kart Tasarımcısı tarafından eklenebilir; ancak yeni bir **gece aksiyonu tipi** eklemek kod değişikliği gerektirir.

## 4. Faz Akışı

```
lobby ──(anlatıcı başlatır)──► role_reveal ──► night ──► morning ──► day ──► voting ──┐
                                                ▲                                     │
                                                └───────(kazanan yoksa)───────────────┘
                                         (kazanan varsa herhangi bir fazdan) ──► mvp_voting ──► finished
```

### 4.1 `role_reveal`
- Her oyuncu kendi rol kartını görür ve "Gördüm" der.
- Herkes onayladığında (veya anlatıcı zorla ilerletirse) `night` başlar.

### 4.2 `night`
- Gece aksiyonu olan canlı oyuncular aksiyonlarını gönderir (`night_actions`).
- Vampirler kendi aralarında gizli sohbet kanalını kullanabilir.
- Süre: oda ayarı (varsayılan 60 sn). Süre dolunca göndermeyenlerin aksiyonu atlanır.
- Anlatıcı "Geceyi Çöz" dediğinde gece sonucu hesaplanır.

### 4.3 Gece Çözümleme Sırası (deterministik)
1. Doktorun korumasını uygula.
2. Vampir hedefini belirle (çoğunluk).
3. Hedef korunuyorsa → kimse ölmez. Korunmuyorsa → hedef ölür.
4. Ölen Avcı ise → Avcı aksiyonu sabah fazında istenir.
5. Gözcü / Sarhoş Köylü / Mezar Kazıcı sonuçlarını yalnızca ilgili oyuncuya yaz. Sorgu sonucu, hedefin `appearsAsTeam` değerine göre verilir (Vampir Lordu ve Köy Delisi → `village`).
6. Haberci notu varsa sabah duyurusuna eklenmek üzere işaretle ve Habercinin hakkını kullanılmış say.
7. Kazanma koşulunu kontrol et.

### 4.4 `morning` – Mizgin Duyurusu
- Gecenin sonucu, şablonlardan rastgele seçilmiş hikâyeleştirilmiş bir metinle `game_events` koleksiyonuna yazılır.
- Örnek şablonlar:
  - Ölüm: *"Mizgin olsun ki… olmasın! {isim} sabah kuyunun başında soluk benzi ve boynundaki iki küçük izle bulundu."*
  - Kurtuluş: *"Köye müjde! Dün gece bir vampir pencereleri yokladı ama doktorun sarımsağı işe yaradı. Kimse ölmedi."*
- Ölen oyuncunun rolü **açıklanmaz** (oda ayarıyla açıklanabilir: `revealRoleOnDeath`).
- Haberci notu varsa gazetenin altında ayrı bir kutuda yayımlanır:
  *"📜 OKUR İHBARI – Gazetemize ulaşan imzasız bir mektupta şöyle yazıyor: '{not}' (Konu: {isim})"*

### 4.5 `day`
- Canlı oyuncular tartışır (yüz yüze veya uygulama içi sohbet).
- Süre: oda ayarı (varsayılan 180 sn). Anlatıcı erken bitirebilir.

### 4.6 `voting`
- Her canlı oyuncu bir oyuncuya oy verir veya "pas" der. Oylar oylama süresince gizlidir.
- Muhtarın oyu 2 sayılır.
- En çok oyu alan oyuncu elenir. **Eşitlikte kimse elenmez.**
- Elenen Avcı ise hemen bir oyuncuyu yanında götürür.
- Elenen **Köy Delisi** ise oyun **hemen** biter, Köy Delisi kazanır (Avcı kuralı dâhil başka hiçbir şey uygulanmaz).
- Kazanma kontrolü yapılır; kazanan yoksa yeni gece başlar.

## 5. Kazanma Koşulları

Kontrol her ölümden sonra, aşağıdaki **sırayla** yapılır:
1. **Köy Delisi kazanır:** Köy Delisi gündüz oylamasıyla elendi. (Diğer tüm koşullardan önce gelir.)
2. **Köy kazanır:** Canlı vampir sayısı (Vampir Lordu dâhil) 0. Hayattaki Köy Delisi kaybeder.
3. **Vampirler kazanır:** Canlı vampir sayısı ≥ canlı vampir olmayan oyuncu sayısı (Köy Delisi dâhil). Hayattaki Köy Delisi kaybeder.

## 6. Oyun Sonu

1. Tüm roller açıklanır (Sarhoş Köylü dâhil).
2. **MVP oylaması** (60 sn): her oyuncu kendisi hariç bir oyuncuyu seçer. En çok oyu alan "Gecenin Yıldızı" olur. Eşitlikte tümü MVP sayılır.
3. **XP dağıtımı:**
   - Katılım: +20 XP
   - Kazanan takım: +30 XP (Köy Delisi tek başına kazanırsa: +50 XP)
   - Hayatta kalma: +10 XP
   - MVP: +25 XP
4. **Ödül kartı dağıtımı** (bkz. Bölüm 7).
5. Oyuncu istatistikleri (`user_stats`) güncellenir, başarımlar kontrol edilir.

## 7. Ödül Kartı Kuralları

Her kartın bir **kazanma koşulu** (`awardRule`) vardır. Oyun bitince tüm koşullar oyunculara uygulanır.

| awardRule | Koşul | Örnek Kart | Nadirlik |
|-----------|-------|-----------|----------|
| `participation` | Oyunu sonuna kadar oynadı | Köy Meydanı | Sıradan |
| `win_as_vampire` | Vampir olarak kazandı | Gecenin Efendisi | Nadir |
| `win_as_village` | Köy takımında kazandı | Şafağın Bekçileri | Sıradan |
| `sneakiest_vampire` | Vampir olarak hiç oy almadan kazandı | Gecenin En Sinsi Vampiri | Destansı |
| `doctor_save` | Doktor olarak en az 1 kişiyi kurtardı | Kurtarıcı Doktor | Nadir |
| `seer_found_vampire` | Gözcü olarak bir vampiri buldu | Keskin Gözlü Köylü | Nadir |
| `hunter_took_vampire` | Avcı olarak bir vampiri yanında götürdü | Son Kurşun | Destansı |
| `mvp` | MVP seçildi | Gecenin Yıldızı | Destansı |
| `survivor_all_nights` | Hiç ölmeden kazanan takımda yer aldı | Ölümsüz Köylü | Nadir |
| `jester_win` | Köy Delisi olarak oylamayla elenip kazandı | Son Gülen Deli | Destansı |
| `herald_hit` | Haberci olarak notunda bir vampiri hedef gösterdi | Manşet | Nadir |
| `lord_fooled_seer` | Vampir Lordu olarak Gözcü tarafından sorgulandı ve vampirler kazandı | Maskeli Lord | Destansı |
| `lucky_drop` | Her oyuncu için %3 ihtimal | Kanlı Ay | Efsanevi |

- Aynı karta tekrar sahip olunursa kartın `count` değeri artar (takas için ileride kullanılabilir).
- Yeni kazanılan kartlar oyun sonunda **kart açma animasyonu** ile gösterilir.
- Kartın ait olduğu set tamamlanırsa `set_complete` başarımı verilir.

## 8. Seviye ve Unvanlar

- Seviye: `level = floor(sqrt(xp / 50)) + 1`
- Unvanlar:

| Seviye | Unvan |
|--------|-------|
| 1–2 | Acemi Köylü |
| 3–5 | Meraklı Komşu |
| 6–9 | Köy Bekçisi |
| 10–14 | Gece Avcısı |
| 15+ | Vampizgin Efsanesi |

## 9. Kenar Durumları

| Durum | Davranış |
|-------|----------|
| Oyuncu oyun sırasında bağlantıyı kaybeder | Oyuncu canlı kalır; aksiyon göndermezse atlanır. 3 tur boyunca bağlanmazsa anlatıcı onu "terk etti" olarak eleyebilir. |
| Anlatıcı oyundan çıkar | Oyun `paused` olur. 5 dk içinde dönmezse oyun `abandoned` olarak kapanır; kart dağıtılmaz. |
| Lobide oyuncu sayısı 5'in altında | "Başlat" butonu pasif. |
| Gece hiç vampir aksiyonu gelmez | Kimse ölmez. |
| Oylamada herkes pas der | Kimse elenmez. |
| Köy Delisi ile başka biri oylamada eşit | Eşitlikte kimse elenmez; Köy Delisi kazanamaz. |
| Son vampir ölürken Köy Delisi de hayatta | Köy kazanır, Köy Delisi kaybeder. |
| Haberci notunu yazmadan ölür | Hakkı kaybolur. |
| Vampirler Köy Delisini ısırır | Köy Delisi ölür ve kaybeder; oyun devam eder. |
