import 'dart:math';

/// Oda katılım kodu – docs/modules/room-lobby.md §4 madde 1
/// Karışan karakterler (0/O, 1/I) alfabede yok.
abstract final class RoomCode {
  static const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static const length = 6;

  static String generate([Random? rng]) {
    final r = rng ?? Random.secure();
    return List.generate(length, (_) => alphabet[r.nextInt(alphabet.length)]).join();
  }

  /// Kullanıcının yazdığını normalize eder (büyük harf, boşluksuz; O→0 değil, 0→O değil: alfabede yoklar).
  static String normalize(String input) => input.trim().toUpperCase().replaceAll(' ', '');

  static bool isValid(String code) =>
      code.length == length && code.split('').every(alphabet.contains);
}
