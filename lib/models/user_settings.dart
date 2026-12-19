// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md

/// users.settings (gömülü)
class UserSettings {
  const UserSettings({
    this.theme = 'dark',
    this.sound = true,
    this.vibration = true,
  });

  final String theme;
  final bool sound;
  final bool vibration;

  factory UserSettings.fromMap(Map<String, dynamic> map) => UserSettings(
        theme: map['theme'] as String? ?? 'dark',
        sound: map['sound'] as bool? ?? true,
        vibration: map['vibration'] as bool? ?? true,
      );

  Map<String, dynamic> toMap() => {
        'theme': theme,
        'sound': sound,
        'vibration': vibration,
      };

  UserSettings copyWith({
    String? theme,
    bool? sound,
    bool? vibration,
  }) =>
      UserSettings(
        theme: theme ?? this.theme,
        sound: sound ?? this.sound,
        vibration: vibration ?? this.vibration,
      );
}
