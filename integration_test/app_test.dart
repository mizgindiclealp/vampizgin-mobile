import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:vampizgin/main.dart' as app;

/// Uçtan uca duman testi (gerçek Firebase, emülatör/cihaz üzerinde) – prompts/11 görev 4
///
/// Çalıştırma:  flutter test integration_test -d emulator-5554
///
/// Uygulama açılır, oturum yoksa giriş ekranına gelinir ve form doğrulaması çalışır;
/// oturum varsa ana sayfa açılır. Kayıt → oda → oyun → albüm akışı gerçek hesaplar ve
/// bot oyuncularla elle doğrulandı (docs/test-report.md §3).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Uygulama açılır ve giriş ya da ana sayfaya yönlenir', (t) async {
    await app.main();
    // Splash + Firebase oturum kontrolü
    for (var i = 0; i < 30; i++) {
      await t.pump(const Duration(milliseconds: 500));
      if (find.text('Köye Hoş Geldin').evaluate().isNotEmpty || find.byType(NavigationBar).evaluate().isNotEmpty) break;
    }

    final onLogin = find.text('Köye Hoş Geldin').evaluate().isNotEmpty;
    final onHome = find.byType(NavigationBar).evaluate().isNotEmpty;
    expect(onLogin || onHome, isTrue, reason: 'Ne giriş ekranı ne ana sayfa açıldı');

    if (onLogin) {
      await t.tap(find.text('Giriş Yap'));
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('Geçerli bir e-posta gir.'), findsOneWidget);

      await t.tap(find.text('Kayıt ol'));
      await t.pumpAndSettle();
      expect(find.byType(TextFormField), findsWidgets);
    } else {
      // Alt sekmeler: Ana Sayfa → Kartlar → Liderlik
      await t.tap(find.byIcon(Icons.style_outlined).first);
      await t.pump(const Duration(seconds: 2));
      expect(find.text('Kart Albümü'), findsOneWidget);
    }
  });
}
