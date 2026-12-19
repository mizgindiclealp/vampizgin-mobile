import 'package:flutter_test/flutter_test.dart';
import 'package:vampizgin/core/utils/validators.dart';

/// docs/modules/auth.md §4 validasyon tablosu
void main() {
  group('username', () {
    test('geçerli', () {
      expect(Validators.username('mizgin_42'), isNull);
      expect(Validators.username('abc'), isNull);
    });
    test('geçersiz', () {
      expect(Validators.username('ab'), isNotNull); // kısa
      expect(Validators.username('a' * 21), isNotNull); // uzun
      expect(Validators.username('Mizgin'), isNotNull); // büyük harf
      expect(Validators.username('miz gin'), isNotNull); // boşluk
      expect(Validators.username('mizgin!'), isNotNull); // özel karakter
      expect(Validators.username(null), isNotNull);
    });
  });

  test('displayName', () {
    expect(Validators.displayName('Mizgin'), isNull);
    expect(Validators.displayName('M'), isNotNull);
    expect(Validators.displayName('x' * 25), isNotNull);
  });

  test('email', () {
    expect(Validators.email('mizgin@ornek.com'), isNull);
    expect(Validators.email('mizgin@'), isNotNull);
    expect(Validators.email('mizgin.com'), isNotNull);
  });

  test('password (T-AUTH-03)', () {
    expect(Validators.password('vampir123'), isNull);
    expect(Validators.password('kısa1'), isNotNull); // < 8
    expect(Validators.password('sadeceharf'), isNotNull); // rakam yok
    expect(Validators.password('12345678'), isNotNull); // harf yok
  });

  test('confirm', () {
    final check = Validators.confirm(() => 'vampir123');
    expect(check('vampir123'), isNull);
    expect(check('vampir124'), isNotNull);
  });
}
