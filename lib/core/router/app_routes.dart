/// Tüm ekranların rota tanımları – docs/05-ui-ux-guidelines.md §4 (S01–S32)
///
/// [path]    go_router kalıbı (parametreli olabilir)
/// [demo]    Ekran Haritası'ndan açarken kullanılan örnek adres
enum AppRoute {
  // Kimlik doğrulama
  splash('S01', 'Splash', '/'),
  login('S02', 'Giriş', '/login'),
  register('S03', 'Kayıt', '/register'),
  forgotPassword('S04', 'Şifremi Unuttum', '/forgot-password'),

  // Ana sayfa, oda, lobi
  home('S05', 'Ana Sayfa', '/home'),
  roomCreate('S06', 'Oda Kur', '/room/create'),
  roomJoin('S07', 'Odaya Katıl', '/room/join'),
  lobby('S08', 'Lobi', '/room/:roomId', demoPath: '/room/demo'),

  // Oyun
  roleReveal('S09', 'Rol Gösterimi', '/game/:gameId/role', demoPath: '/game/demo/role'),
  game('S10–S12', 'Oyun (Gece / Sabah / Gündüz)', '/game/:gameId', demoPath: '/game/demo'),
  narrator('S13', 'Anlatıcı Paneli', '/game/:gameId/narrator', demoPath: '/game/demo/narrator'),
  gameResult('S14', 'Oyun Sonu ve MVP', '/game/:gameId/result', demoPath: '/game/demo/result'),
  rewards('S15', 'Kart Ödülü', '/game/:gameId/rewards', demoPath: '/game/demo/rewards'),

  // Kartlar
  cards('S16', 'Kart Albümü', '/cards'),
  cardDetail('S17', 'Kart Detay', '/cards/:cardId', demoPath: '/cards/demo'),

  // Profil ve sosyal
  profileEdit('S19', 'Profil Düzenle', '/profile/edit'),
  profile('S18', 'Profil', '/profile/:uid', demoPath: '/profile/me'),
  // Başka bir oyuncunun profili: sekme kabuğunun DIŞINDA açılır (kabuk içindeki
  // rotayı üstüne push etmek "keyReservation" hatası verir).
  userProfile('S18', 'Oyuncu Profili', '/user/:uid', demoPath: '/user/me'),
  history('S20', 'Oyun Geçmişi', '/history'),
  historyDetail('S21', 'Oyun Geçmişi Detay', '/history/:gameId', demoPath: '/history/demo'),
  leaderboard('S22', 'Liderlik Tablosu', '/leaderboard'),
  friends('S23', 'Arkadaşlar', '/friends'),
  notifications('S24', 'Bildirimler', '/notifications'),
  settings('S25', 'Ayarlar', '/settings'),
  rules('S26', 'Nasıl Oynanır', '/rules'),

  // Yönetim
  admin('S27', 'Yönetim Paneli / İstatistik', '/admin'),
  adminUsers('S28', 'Kullanıcı ve Rol Yönetimi', '/admin/users'),
  adminCards('S29', 'Kart Yönetimi', '/admin/cards'),
  adminCardEdit('S30', 'Kart Oluştur / Düzenle', '/admin/cards/edit', demoPath: '/admin/cards/edit?cardId=demo'),
  adminGameRoles('S31', 'Karakter Rolü Yönetimi', '/admin/game-roles'),
  adminReports('S32', 'Şikâyet Yönetimi', '/admin/reports'),

  // Geliştirme aracı (teslimde kaldırılacak)
  devScreens('DEV', 'Ekran Haritası', '/dev/screens');

  const AppRoute(this.screenId, this.title, this.path, {this.demoPath});

  final String screenId;
  final String title;
  final String path;
  final String? demoPath;

  String get demo => demoPath ?? path;
}
