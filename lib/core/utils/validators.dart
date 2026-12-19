/// Form doğrulayıcıları – docs/modules/auth.md §4
/// Her fonksiyon geçerliyse null, değilse Türkçe hata mesajı döndürür.
abstract final class Validators {
  static final _username = RegExp(r'^[a-z0-9_]{3,20}$');
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _hasLetter = RegExp(r'[A-Za-zÇĞİÖŞÜçğıöşü]');
  static final _hasDigit = RegExp(r'\d');

  /// FR-AUTH-02
  static String? username(String? v) {
    final s = (v ?? '').trim();
    if (!_username.hasMatch(s)) {
      return 'Kullanıcı adı 3–20 karakter olmalı, yalnızca küçük harf, rakam ve _ içerebilir.';
    }
    return null;
  }

  static String? displayName(String? v) {
    final s = (v ?? '').trim();
    if (s.length < 2 || s.length > 24) return 'Görünen ad 2–24 karakter olmalı.';
    return null;
  }

  static String? email(String? v) {
    if (!_email.hasMatch((v ?? '').trim())) return 'Geçerli bir e-posta gir.';
    return null;
  }

  static String? password(String? v) {
    final s = v ?? '';
    if (s.length < 8 || !_hasLetter.hasMatch(s) || !_hasDigit.hasMatch(s)) {
      return 'Şifre en az 8 karakter, bir harf ve bir rakam içermeli.';
    }
    return null;
  }

  /// Giriş ekranında yalnızca boş olmamasını kontrol ederiz (kurallar kayıtta uygulanır).
  static String? required(String? v, [String field = 'Bu alan']) {
    if ((v ?? '').trim().isEmpty) return '$field boş bırakılamaz.';
    return null;
  }

  static String? Function(String?) confirm(String Function() original) =>
      (v) => v == original() ? null : 'Şifreler eşleşmiyor.';
}
