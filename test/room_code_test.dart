import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vampizgin/core/utils/room_code.dart';

void main() {
  test('6 haneli, yalnızca izinli karakterler', () {
    final rng = Random(1);
    for (var i = 0; i < 200; i++) {
      final c = RoomCode.generate(rng);
      expect(c.length, 6);
      expect(RoomCode.isValid(c), isTrue, reason: c);
      expect(c, isNot(matches(RegExp('[01OI]'))));
    }
  });

  test('normalize + doğrulama', () {
    expect(RoomCode.normalize(' ab c2 34 '), 'ABC234');
    expect(RoomCode.isValid('ABC234'), isTrue);
    expect(RoomCode.isValid('ABC23'), isFalse);
    expect(RoomCode.isValid('ABC10O'), isFalse);
  });
}
