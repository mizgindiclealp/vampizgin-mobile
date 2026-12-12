# Prompt 03 – Security Rules ve Kural Testleri

**Bağlam:** `04-database-design.md`, `06-authentication-authorization.md`, mevcut `/firestore.rules` (taslak)
**Ön koşul:** Node.js + `npm i -g firebase-tools`, `firebase init emulators firestore`

---

```
# ROL
Sen Firebase Security Rules konusunda uzman bir geliştiricisin.

# BAĞLAM
[dosya içerikleri + firestore.rules taslağı]

# GÖREV
1. firestore.rules taslağını incele; 06-authentication-authorization.md §2.4 CRUD tablosu ve
   §4 kritik kurallarıyla birebir uyumlu hâle getir. Taslakta tutarsızlık veya güvenlik açığı
   görürsen listele ve düzelt.
2. Firestore'un get() limitine (istek başına 10, batch'te 20) dikkat et; anlatıcının faz geçişi
   batch'lerinde limitin aşılmayacağını açıkla.
3. test/rules/ altında @firebase/rules-unit-testing (Node, TypeScript veya JS) ile
   06 §6'daki AZ-01 … AZ-12 senaryolarının hepsi için test yaz. Ayrıca:
   - Oyuncu başka bir oyuncunun oyunu okuyamaz (votes).
   - Anlatıcı olmayan biri user_cards yazamaz.
   - Bitmemiş oyun için user_cards yazılamaz.
4. firestore.indexes.json: 04-database-design §5'teki indeksler.

# KISITLAR
- Kurallar dokümana uymuyorsa dokümanı değil kuralı değiştir; doküman eksikse öneri olarak yaz.

# ÇIKTI
firestore.rules, firestore.indexes.json, test dosyaları, package.json, çalıştırma komutu.

# KABUL KRİTERLERİ
- `firebase emulators:exec "npm test"` tüm testleri geçer.
- `firebase deploy --only firestore` hatasız.
```
