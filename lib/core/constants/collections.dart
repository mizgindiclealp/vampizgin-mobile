/// Firestore koleksiyon adları – docs/04-database-design.md §2
/// Kodda koleksiyon adları string olarak YAZILMAZ; yalnızca bu sabitler kullanılır.
abstract final class Collections {
  // Kök koleksiyonlar
  static const users = 'users'; // 1
  static const roles = 'roles'; // 2
  static const permissions = 'permissions'; // 3
  static const gameRoles = 'game_roles'; // 4
  static const rooms = 'rooms'; // 5
  static const games = 'games'; // 7
  static const cardSets = 'card_sets'; // 15
  static const cards = 'cards'; // 16
  static const achievements = 'achievements'; // 18
  static const userStats = 'user_stats'; // 20
  static const seasons = 'seasons'; // 21
  static const friendships = 'friendships'; // 22
  static const reports = 'reports'; // 24
  static const moderationLogs = 'moderation_logs'; // 25
}

/// Alt koleksiyon adları (üst dokümanın altında).
abstract final class SubCollections {
  // rooms/{roomId}/...
  static const roomMembers = 'members'; // 6

  // games/{gameId}/...
  static const gamePlayers = 'players'; // 8
  static const gameSecrets = 'secrets'; // 9
  static const nightActions = 'night_actions'; // 10
  static const votes = 'votes'; // 11
  static const gameEvents = 'events'; // 12
  static const chatMessages = 'messages'; // 13
  static const mvpVotes = 'mvp_votes'; // 14

  // users/{uid}/...
  static const userCards = 'cards'; // 17
  static const userAchievements = 'achievements'; // 19
  static const notifications = 'notifications'; // 23
}
