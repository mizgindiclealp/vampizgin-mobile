/// Uygulama yetkileri – docs/06-authentication-authorization.md §2.2
/// [key] Firestore'daki `permissions/{key}` ve `roles.permissions[]` değerleriyle birebir aynıdır.
enum AppPermission {
  roomCreate('room.create'),
  roomJoin('room.join'),
  cardRead('card.read'),
  cardCreate('card.create'),
  cardUpdate('card.update'),
  cardDelete('card.delete'),
  cardSetManage('card_set.manage'),
  gameRoleManage('game_role.manage'),
  achievementManage('achievement.manage'),
  userReadAll('user.read_all'),
  userRoleChange('user.role_change'),
  roleManage('role.manage'),
  userModerate('user.moderate'),
  reportCreate('report.create'),
  reportManage('report.manage'),
  statsRead('stats.read'),
  seasonManage('season.manage');

  const AppPermission(this.key);

  final String key;

  static AppPermission? fromKey(String key) {
    for (final p in values) {
      if (p.key == key) return p;
    }
    return null;
  }
}
