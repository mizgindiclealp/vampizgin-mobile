// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md

/// rooms.settings / games.settings (gömülü)
class RoomSettings {
  const RoomSettings({
    this.maxPlayers = 12,
    this.enabledRoleIds = const [],
    this.nightSeconds = 60,
    this.daySeconds = 180,
    this.voteSeconds = 60,
    this.revealRoleOnDeath = false,
    this.vampireChat = true,
  });

  final int maxPlayers;
  final List<String> enabledRoleIds;
  final int nightSeconds;
  final int daySeconds;
  final int voteSeconds;
  final bool revealRoleOnDeath;
  final bool vampireChat;

  factory RoomSettings.fromMap(Map<String, dynamic> map) => RoomSettings(
        maxPlayers: (map['maxPlayers'] as num?)?.toInt() ?? 12,
        enabledRoleIds: List<String>.from(map['enabledRoleIds'] as List? ?? const []),
        nightSeconds: (map['nightSeconds'] as num?)?.toInt() ?? 60,
        daySeconds: (map['daySeconds'] as num?)?.toInt() ?? 180,
        voteSeconds: (map['voteSeconds'] as num?)?.toInt() ?? 60,
        revealRoleOnDeath: map['revealRoleOnDeath'] as bool? ?? false,
        vampireChat: map['vampireChat'] as bool? ?? true,
      );

  Map<String, dynamic> toMap() => {
        'maxPlayers': maxPlayers,
        'enabledRoleIds': enabledRoleIds,
        'nightSeconds': nightSeconds,
        'daySeconds': daySeconds,
        'voteSeconds': voteSeconds,
        'revealRoleOnDeath': revealRoleOnDeath,
        'vampireChat': vampireChat,
      };

  RoomSettings copyWith({
    int? maxPlayers,
    List<String>? enabledRoleIds,
    int? nightSeconds,
    int? daySeconds,
    int? voteSeconds,
    bool? revealRoleOnDeath,
    bool? vampireChat,
  }) =>
      RoomSettings(
        maxPlayers: maxPlayers ?? this.maxPlayers,
        enabledRoleIds: enabledRoleIds ?? this.enabledRoleIds,
        nightSeconds: nightSeconds ?? this.nightSeconds,
        daySeconds: daySeconds ?? this.daySeconds,
        voteSeconds: voteSeconds ?? this.voteSeconds,
        revealRoleOnDeath: revealRoleOnDeath ?? this.revealRoleOnDeath,
        vampireChat: vampireChat ?? this.vampireChat,
      );
}
