# Modül: Kimlik Doğrulama (auth)

## 1. Amaç ve Kapsam
Kullanıcıların kayıt olması, giriş/çıkış yapması, oturumun korunması ve şifre sıfırlama. Rol ve durum (askı) bilgisinin uygulama genelinde erişilebilir olması.

**Gereksinimler:** FR-AUTH-01 … FR-AUTH-08

## 2. Veri Modelleri
- `users/{uid}` – bkz. `04-database-design.md` §4.1
- `user_stats/{uid}` – kayıtta sıfır değerlerle oluşturulur (§4.20)
- `roles/{roleId}` – yetki seti için okunur (§4.2)

## 3. Ekranlar
| ID | Ekran | Davranış |
|----|-------|----------|
| S01 | Splash | Logo + ay animasyonu. `authStateChanges` ilk değeri gelince: oturum yoksa `/login`, varsa `users` dokümanı okunur → `suspended` ise askı bilgi ekranı (diyalog), değilse `/home`. |
| S02 | Giriş | E-posta, şifre (göster/gizle), "Giriş Yap", "Şifremi unuttum", "Hesabın yok mu? Kayıt ol". |
| S03 | Kayıt | Kullanıcı adı, görünen ad, e-posta, şifre, şifre tekrar, avatar seçici (8 hazır avatar). |
| S04 | Şifremi Unuttum | E-posta alanı → "Bağlantı gönder" → başarı mesajı. |

## 4. İş Kuralları ve Validasyon
| Alan | Kural | Hata mesajı |
|------|-------|-------------|
| username | 3–20 karakter, `^[a-z0-9_]+$`, benzersiz | "Kullanıcı adı 3–20 karakter olmalı, yalnızca küçük harf, rakam ve _ içerebilir" / "Bu kullanıcı adı alınmış" |
| displayName | 2–24 karakter | "Görünen ad 2–24 karakter olmalı" |
| email | geçerli e-posta | "Geçerli bir e-posta gir" |
| password | ≥8, en az 1 harf + 1 rakam | "Şifre en az 8 karakter, bir harf ve bir rakam içermeli" |
| passwordConfirm | password ile aynı | "Şifreler eşleşmiyor" |

Kayıt sırası (P-008'de güncellendi):
1. `createUserWithEmailAndPassword`.
2. Kullanıcı adı benzersizlik sorgusu. *(Kurallar `users` okumayı yalnızca oturum açmış kullanıcıya izin verdiği için sorgu hesap oluşturulduktan sonra yapılır.)*
3. Batch: `users/{uid}` (`role: 'player'`, `status: 'active'`) + `user_stats/{uid}` (xp 0, level 1, title "Acemi Köylü").
4. 2. veya 3. adım başarısız olursa Auth kullanıcısı silinir ve hata gösterilir ("Bu kullanıcı adı alınmış").

Avatarlar görsel dosyası gerektirmeyen 8 emoji avatardır (`lib/widgets/common/avatar_circle.dart`, `avatar_1` … `avatar_8`).

## 5. Backend İletişimi
| İşlem | Servis | Repository metodu |
|-------|--------|-------------------|
| Kayıt | FirebaseAuth + Firestore batch | `AuthRepository.register(RegisterInput)` |
| Giriş | FirebaseAuth | `AuthRepository.signIn(email, password)` |
| Çıkış | FirebaseAuth | `AuthRepository.signOut()` |
| Şifre sıfırlama | FirebaseAuth | `AuthRepository.sendPasswordReset(email)` |
| Mevcut kullanıcı | Firestore stream | `UserRepository.watchUser(uid)` |
| Yetkiler | Firestore stream | `RoleRepository.watchRole(roleId)` |

Provider'lar: `authStateProvider`, `currentUserProvider` (AppUser?), `currentPermissionsProvider` (Set<AppPermission>).

## 6. Yetkilendirme
- Kayıt/giriş ekranları yalnızca oturumsuz kullanıcıya açık; oturumlu kullanıcı `/home`'a yönlendirilir.
- `users` create kuralı rolün `player`, durumun `active` olmasını zorunlu kılar.

## 7. Hata Yönetimi
| Firebase kodu | Mesaj |
|---------------|-------|
| `invalid-credential`, `user-not-found`, `wrong-password` | "E-posta veya şifre hatalı" |
| `email-already-in-use` | "Bu e-posta ile zaten bir hesap var" |
| `too-many-requests` | "Çok fazla deneme yaptın, biraz sonra tekrar dene" |
| `network-request-failed` | "İnternet bağlantını kontrol et" |

## 8. Diğer Modüllerle İlişki
- Tüm modüller `currentUserProvider` ve `currentPermissionsProvider`'a bağımlıdır.
- Router guard'ı bu modülün provider'larını kullanır.

## 9. Test Senaryoları
| # | Senaryo | Beklenen |
|---|---------|----------|
| T-AUTH-01 | Geçerli bilgilerle kayıt | `users` ve `user_stats` oluşur, `/home` açılır |
| T-AUTH-02 | Alınmış kullanıcı adı | "Bu kullanıcı adı alınmış" |
| T-AUTH-03 | Zayıf şifre | Validasyon hatası, istek gönderilmez |
| T-AUTH-04 | Hatalı şifreyle giriş | "E-posta veya şifre hatalı" |
| T-AUTH-05 | Uygulamayı kapatıp aç | Oturum korunur |
| T-AUTH-06 | Çıkış | `/login`'e döner, geri tuşu ana sayfaya götürmez |
| T-AUTH-07 | Askıdaki kullanıcı giriş | Askı bilgi ekranı |
