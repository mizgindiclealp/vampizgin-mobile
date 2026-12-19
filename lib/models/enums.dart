// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md

enum SystemRole {
  admin('admin'),
  designer('designer'),
  moderator('moderator'),
  player('player'),
  spectator('spectator');

  const SystemRole(this.value);

  /// Firestore'da saklanan değer.
  final String value;

  static SystemRole fromValue(String? v, [SystemRole fallback = SystemRole.player]) =>
      values.firstWhere((e) => e.value == v, orElse: () => fallback);
}

enum UserStatus {
  active('active'),
  warned('warned'),
  suspended('suspended');

  const UserStatus(this.value);

  /// Firestore'da saklanan değer.
  final String value;

  static UserStatus fromValue(String? v, [UserStatus fallback = UserStatus.active]) =>
      values.firstWhere((e) => e.value == v, orElse: () => fallback);
}

enum Team {
  village('village'),
  vampire('vampire'),
  neutral('neutral');

  const Team(this.value);

  /// Firestore'da saklanan değer.
  final String value;

  static Team fromValue(String? v, [Team fallback = Team.village]) =>
      values.firstWhere((e) => e.value == v, orElse: () => fallback);
}

enum WinCondition {
  team('team'),
  votedOut('voted_out');

  const WinCondition(this.value);

  /// Firestore'da saklanan değer.
  final String value;

  static WinCondition fromValue(String? v, [WinCondition fallback = WinCondition.team]) =>
      values.firstWhere((e) => e.value == v, orElse: () => fallback);
}

enum NightActionType {
  bite('bite'),
  protect('protect'),
  inspect('inspect'),
  dig('dig'),
  heraldNote('herald_note'),
  hunterShot('hunter_shot');

  const NightActionType(this.value);

  /// Firestore'da saklanan değer.
  final String value;

  static NightActionType fromValue(String? v, [NightActionType fallback = NightActionType.bite]) =>
      values.firstWhere((e) => e.value == v, orElse: () => fallback);
}

enum PermissionAction {
  create('create'),
  read('read'),
  update('update'),
  delete('delete'),
  manage('manage');

  const PermissionAction(this.value);

  /// Firestore'da saklanan değer.
  final String value;

  static PermissionAction fromValue(String? v, [PermissionAction fallback = PermissionAction.read]) =>
      values.firstWhere((e) => e.value == v, orElse: () => fallback);
}

enum RoomStatus {
  open('open'),
  inGame('in_game'),
  closed('closed');

  const RoomStatus(this.value);

  /// Firestore'da saklanan değer.
  final String value;

  static RoomStatus fromValue(String? v, [RoomStatus fallback = RoomStatus.open]) =>
      values.firstWhere((e) => e.value == v, orElse: () => fallback);
}

enum GameStatus {
  active('active'),
  paused('paused'),
  finished('finished'),
  abandoned('abandoned');

  const GameStatus(this.value);

  /// Firestore'da saklanan değer.
  final String value;

  static GameStatus fromValue(String? v, [GameStatus fallback = GameStatus.active]) =>
      values.firstWhere((e) => e.value == v, orElse: () => fallback);
}

enum GamePhase {
  roleReveal('role_reveal'),
  night('night'),
  morning('morning'),
  day('day'),
  voting('voting'),
  mvpVoting('mvp_voting'),
  finished('finished');

  const GamePhase(this.value);

  /// Firestore'da saklanan değer.
  final String value;

  static GamePhase fromValue(String? v, [GamePhase fallback = GamePhase.roleReveal]) =>
      values.firstWhere((e) => e.value == v, orElse: () => fallback);
}

enum WinnerTeam {
  village('village'),
  vampire('vampire'),
  jester('jester');

  const WinnerTeam(this.value);

  /// Firestore'da saklanan değer.
  final String value;

  static WinnerTeam fromValue(String? v, [WinnerTeam fallback = WinnerTeam.village]) =>
      values.firstWhere((e) => e.value == v, orElse: () => fallback);
}

enum DeathCause {
  bitten('bitten'),
  voted('voted'),
  hunter('hunter'),
  left('left');

  const DeathCause(this.value);

  /// Firestore'da saklanan değer.
  final String value;

  static DeathCause fromValue(String? v, [DeathCause fallback = DeathCause.bitten]) =>
      values.firstWhere((e) => e.value == v, orElse: () => fallback);
}

enum GameEventType {
  gameStarted('game_started'),
  mizgin('mizgin'),
  heraldNote('herald_note'),
  death('death'),
  saved('saved'),
  voteResult('vote_result'),
  hunterShot('hunter_shot'),
  gameOver('game_over');

  const GameEventType(this.value);

  /// Firestore'da saklanan değer.
  final String value;

  static GameEventType fromValue(String? v, [GameEventType fallback = GameEventType.mizgin]) =>
      values.firstWhere((e) => e.value == v, orElse: () => fallback);
}

enum ChatChannel {
  public('public'),
  vampire('vampire'),
  dead('dead');

  const ChatChannel(this.value);

  /// Firestore'da saklanan değer.
  final String value;

  static ChatChannel fromValue(String? v, [ChatChannel fallback = ChatChannel.public]) =>
      values.firstWhere((e) => e.value == v, orElse: () => fallback);
}

enum AwardRule {
  participation('participation'),
  winAsVampire('win_as_vampire'),
  winAsVillage('win_as_village'),
  sneakiestVampire('sneakiest_vampire'),
  doctorSave('doctor_save'),
  seerFoundVampire('seer_found_vampire'),
  hunterTookVampire('hunter_took_vampire'),
  mvp('mvp'),
  survivorAllNights('survivor_all_nights'),
  jesterWin('jester_win'),
  heraldHit('herald_hit'),
  lordFooledSeer('lord_fooled_seer'),
  luckyDrop('lucky_drop');

  const AwardRule(this.value);

  /// Firestore'da saklanan değer.
  final String value;

  static AwardRule fromValue(String? v, [AwardRule fallback = AwardRule.participation]) =>
      values.firstWhere((e) => e.value == v, orElse: () => fallback);
}

enum AchievementCondition {
  gamesPlayed('games_played'),
  wins('wins'),
  winsAsRole('wins_as_role'),
  setComplete('set_complete'),
  mvpCount('mvp_count');

  const AchievementCondition(this.value);

  /// Firestore'da saklanan değer.
  final String value;

  static AchievementCondition fromValue(String? v, [AchievementCondition fallback = AchievementCondition.gamesPlayed]) =>
      values.firstWhere((e) => e.value == v, orElse: () => fallback);
}

enum SeasonStatus {
  upcoming('upcoming'),
  active('active'),
  ended('ended');

  const SeasonStatus(this.value);

  /// Firestore'da saklanan değer.
  final String value;

  static SeasonStatus fromValue(String? v, [SeasonStatus fallback = SeasonStatus.upcoming]) =>
      values.firstWhere((e) => e.value == v, orElse: () => fallback);
}

enum FriendshipStatus {
  pending('pending'),
  accepted('accepted'),
  rejected('rejected');

  const FriendshipStatus(this.value);

  /// Firestore'da saklanan değer.
  final String value;

  static FriendshipStatus fromValue(String? v, [FriendshipStatus fallback = FriendshipStatus.pending]) =>
      values.firstWhere((e) => e.value == v, orElse: () => fallback);
}

enum NotificationType {
  friendRequest('friend_request'),
  roomInvite('room_invite'),
  newCard('new_card'),
  achievement('achievement'),
  moderation('moderation'),
  system('system');

  const NotificationType(this.value);

  /// Firestore'da saklanan değer.
  final String value;

  static NotificationType fromValue(String? v, [NotificationType fallback = NotificationType.system]) =>
      values.firstWhere((e) => e.value == v, orElse: () => fallback);
}

enum ReportReason {
  cheating('cheating'),
  abuse('abuse'),
  inappropriateName('inappropriate_name'),
  other('other');

  const ReportReason(this.value);

  /// Firestore'da saklanan değer.
  final String value;

  static ReportReason fromValue(String? v, [ReportReason fallback = ReportReason.other]) =>
      values.firstWhere((e) => e.value == v, orElse: () => fallback);
}

enum ReportStatus {
  open('open'),
  inReview('in_review'),
  resolved('resolved'),
  dismissed('dismissed');

  const ReportStatus(this.value);

  /// Firestore'da saklanan değer.
  final String value;

  static ReportStatus fromValue(String? v, [ReportStatus fallback = ReportStatus.open]) =>
      values.firstWhere((e) => e.value == v, orElse: () => fallback);
}

enum ModerationActionType {
  warn('warn'),
  suspend('suspend'),
  unsuspend('unsuspend'),
  roleChange('role_change');

  const ModerationActionType(this.value);

  /// Firestore'da saklanan değer.
  final String value;

  static ModerationActionType fromValue(String? v, [ModerationActionType fallback = ModerationActionType.warn]) =>
      values.firstWhere((e) => e.value == v, orElse: () => fallback);
}
