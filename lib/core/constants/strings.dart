/// Kullanıcıya görünen genel metinler.
/// (docs/03-technical-architecture.md §4 madde 8 – ileride i18n'e geçiş için tek yerde)
abstract final class AppStrings {
  static const appName = 'Vampizgin';
  static const tagline = 'Gece düştü. Mizgin geldi.';

  // Ortak durumlar
  static const loading = 'Yükleniyor…';
  static const retry = 'Tekrar dene';
  static const genericError = 'Bir şeyler ters gitti. Lütfen tekrar dene.';
  static const networkError = 'İnternet bağlantını kontrol et.';
  static const noPermission = 'Bu işlem için yetkin yok.';
  static const noPagePermission = 'Bu sayfaya erişim yetkin yok.';

  // Alt navigasyon
  static const navHome = 'Ana Sayfa';
  static const navCards = 'Albüm';
  static const navLeaderboard = 'Liderlik';
  static const navProfile = 'Profil';

  // Geliştirme
  static const placeholderNote = 'Bu ekran henüz yapım aşamasında.';
  static const devScreenIndex = 'Ekran Haritası';
}
