import 'package:flutter_test/flutter_test.dart';
import 'package:vampizgin/core/constants/strings.dart';
import 'package:vampizgin/core/router/app_routes.dart';

/// Genel tutarlılık: uygulama adı ve ekran kimlikleri (docs/05 §4)
void main() {
  test('Uygulama adı Vampizgin', () => expect(AppStrings.appName, 'Vampizgin'));

  test('Her rota benzersiz bir yol kullanır', () {
    final paths = AppRoute.values.map((r) => r.path).toList();
    expect(paths.toSet().length, paths.length);
  });

  test('Ders gereksinimi: en az 15 ekran (S01–S32)', () {
    final screens = AppRoute.values.map((r) => r.screenId).where((id) => id.startsWith('S')).toSet();
    expect(screens.length, greaterThanOrEqualTo(15));
  });
}
