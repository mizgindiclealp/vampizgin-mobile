# Prompt 02 – Modeller, Servisler, Repository İskeletleri ve Seed

**Bağlam:** `03-technical-architecture.md`, `04-database-design.md`, `06-authentication-authorization.md` (§2), `07-game-rules.md` (§3, §7, §8)

---

```
# ROL
Sen deneyimli bir Flutter + Firebase geliştiricisisin. Vampizgin projesinde PDD yaklaşımıyla çalışıyoruz.

# BAĞLAM
[dosya içerikleri]

# GÖREV
1. tool/gen_models.py: 04-database-design.md §4'teki 25 koleksiyonun şemasını tanımlayan ve
   lib/models/ altına Dart modellerini (fromMap/fromDoc/toMap/copyWith) üreten bir Python betiği yaz.
   (Not: İlk taslakta freezed planlanmıştı; sürüm riski nedeniyle üretici betiğe geçildi – 03 §4 madde 3.)
   Alan adları ve tipleri dokümanla BİREBİR aynı olmalı.
   - Timestamp ↔ DateTime dönüşümü; null sunucu zamanı → FieldValue.serverTimestamp().
   - String enum alanları için Dart enum'ları (SystemRole, UserStatus, RoomStatus, GameStatus,
     GamePhase, Team, NightActionType, Rarity, AwardRule, ReportStatus, NotificationType ...)
     ve @JsonValue ile Firestore'daki string değerler.
   - Doküman kimliği gerektiren modellerde `id` alanı (fromFirestore fabrikası ile doldurulur).
2. lib/services/firestore_service.dart: koleksiyon referansları (collections.dart sabitlerini kullan),
   withConverter yardımcıları.
3. lib/repositories/: UserRepository, RoleRepository, RoomRepository, GameRepository,
   CardRepository, AchievementRepository, StatsRepository, SocialRepository,
   NotificationRepository, ReportRepository için arayüz + Firestore implementasyonu
   İSKELETİ (metot imzaları modül dokümanlarından; gövdeler `throw UnimplementedError()`).
4. lib/core/errors/app_exception.dart: FirebaseException → AppException dönüşümü, Türkçe mesajlar.
5. tool/seed_data.dart + admin tarafından çağrılacak SeedService:
   04-database-design §6'daki seed verisi (5 rol + yetkiler, 17 permission, 11 game_role,
   1 set + 13 kart, 6 başarım, 1 aktif sezon). Değerler 06 ve 07 dokümanlarındaki tablolarla aynı.

# KISITLAR
- Dokümanda olmayan alan ekleme. Eksik gördüğün alanı ÇIKTI sonunda öner.
- Repository'ler services katmanını kullanır; Firebase SDK'yı yalnızca services ve repositories kullanır.

# ÇIKTI
Dosyalar + `python tool/gen_models.py` komutu.

# KABUL KRİTERLERİ
- `python tool/gen_models.py` hatasız, `flutter analyze` uyarısız.
- 25 model var; her model için toJson/fromJson round-trip birim testi (test/models/).
- Seed verisi dokümanlarla tutarlı (test/seed_data_test.dart). Firestore'a yazma Prompt 03'teki kurallar yayımlandıktan sonra admin hesabıyla yapılır.
```
