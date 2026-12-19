import 'package:flutter/material.dart';

/// "Gotik Köy Gecesi" renk paleti – docs/05-ui-ux-guidelines.md §1.2
abstract final class AppColors {
  // Koyu tema
  static const background = Color(0xFF0F0D14); // gece göğü
  static const surface = Color(0xFF1C1824); // kartlar, paneller
  static const surfaceHigh = Color(0xFF26212F); // yükseltilmiş yüzey
  static const primary = Color(0xFFB3122E); // kan kırmızısı
  static const secondary = Color(0xFFE8B04B); // mum ışığı altını
  static const moon = Color(0xFFC9C6D9); // ikincil metin
  static const onBackground = Color(0xFFF2EEF7); // ana metin
  static const success = Color(0xFF3FA37A);
  static const error = Color(0xFFE5484D);

  // Açık tema ("gündüz")
  static const lightBackground = Color(0xFFF7F3EC);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightOnBackground = Color(0xFF1C1824);
}

/// Kart nadirlikleri – docs/04-database-design.md §4.16, docs/05 §1.2
enum Rarity {
  common('Sıradan', Color(0xFF9AA0A6)),
  rare('Nadir', Color(0xFF3B82F6)),
  epic('Destansı', Color(0xFFA855F7)),
  legendary('Efsanevi', Color(0xFFE8B04B));

  const Rarity(this.label, this.color);

  /// Kullanıcıya gösterilen ad (renk tek başına anlam taşımaz – erişilebilirlik).
  final String label;
  final Color color;

  /// Firestore'da saklanan değer (common | rare | epic | legendary).
  String get value => name;

  static Rarity fromValue(String? v, [Rarity fallback = Rarity.common]) =>
      values.firstWhere((e) => e.value == v, orElse: () => fallback);
}
