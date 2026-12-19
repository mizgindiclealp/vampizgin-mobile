import '../../models/models.dart';

/// Oyun içi sohbet kanallarının kuralları – FR-GAME-10, FR-GAME-11, FR-GAME-17
/// firestore.rules (games/{id}/messages) ile aynı mantık; arayüz yalnızca izinli kanalları gösterir.
abstract final class ChatRules {
  /// Oyuncunun OKUYABİLDİĞİ kanallar (anlatıcı hepsini okur).
  static List<ChatChannel> readable({
    required Game game,
    required bool isNarrator,
    required bool isAlive,
    required Team? team,
  }) {
    if (isNarrator) return ChatChannel.values;
    return [
      ChatChannel.public,
      if (team == Team.vampire && game.settings.vampireChat) ChatChannel.vampire,
      if (!isAlive) ChatChannel.dead,
    ];
  }

  /// Oyuncunun şu an YAZABİLDİĞİ kanal mı?
  static bool canWrite({
    required ChatChannel channel,
    required Game game,
    required bool isNarrator,
    required bool isAlive,
    required Team? team,
  }) {
    if (isNarrator) return false; // anlatıcı tarafsızdır, yalnızca okur
    final over = game.phase == GamePhase.mvpVoting || game.phase == GamePhase.finished;
    return switch (channel) {
      // Köy meydanı: canlılar, sabah–gündüz–oylama boyunca (gece köy uyur)
      ChatChannel.public => isAlive &&
          (game.phase == GamePhase.morning || game.phase == GamePhase.day || game.phase == GamePhase.voting),
      // Vampir fısıltısı: canlı vampirler, yalnızca gece
      ChatChannel.vampire => isAlive && team == Team.vampire && game.phase == GamePhase.night,
      // Ölüler: elenenler her zaman (oyun bitene kadar)
      ChatChannel.dead => !isAlive && !over,
    };
  }

  static String title(ChatChannel c) => switch (c) {
        ChatChannel.public => '💬 Köy Meydanı',
        ChatChannel.vampire => '🦇 Vampir Fısıltısı',
        ChatChannel.dead => '👻 Ölüler Mezarlığı',
      };

  static String lockedHint(ChatChannel c) => switch (c) {
        ChatChannel.public => 'Köy meydanı sabah ve gündüz açık',
        ChatChannel.vampire => 'Yalnızca gece fısıldayabilirsin',
        ChatChannel.dead => 'Mezarlık sessiz…',
      };
}
