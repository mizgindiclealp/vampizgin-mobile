import 'dart:math';

/// Seviye ve unvan – 07-game-rules §8
abstract final class LevelCalculator {
  /// level = floor(sqrt(xp / 50)) + 1
  static int levelFor(int xp) => sqrt(max(0, xp) / 50).floor() + 1;

  static String titleFor(int level) {
    if (level >= 15) return 'Vampizgin Efsanesi';
    if (level >= 10) return 'Gece Avcısı';
    if (level >= 6) return 'Köy Bekçisi';
    if (level >= 3) return 'Meraklı Komşu';
    return 'Acemi Köylü';
  }

  /// Bir sonraki seviye için gereken toplam XP: 50 × level²
  static int xpForLevel(int level) => 50 * (level - 1) * (level - 1);
}
