import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vampizgin/core/constants/strings.dart';
import 'package:vampizgin/core/seed/seed_data.dart';
import 'package:vampizgin/models/models.dart';
import 'package:vampizgin/screens/auth/login_screen.dart';
import 'package:vampizgin/widgets/cards/game_card_view.dart';
import 'package:vampizgin/widgets/state_views/empty_view.dart';
import 'package:vampizgin/widgets/state_views/error_view.dart';
import 'package:vampizgin/widgets/state_views/loading_view.dart';

/// Widget testleri – prompts/11-testing.md görev 3 · docs/05 §2 (durum ekranları), §1.2 (nadirlik renkleri)
Widget wrap(Widget child) => ProviderScope(child: MaterialApp(home: Scaffold(body: child)));

void main() {
  group('Durum ekranları', () {
    testWidgets('LoadingView mesajı gösterir', (t) async {
      await t.pumpWidget(wrap(const LoadingView()));
      await t.pump(const Duration(milliseconds: 100));
      expect(find.text(AppStrings.loading), findsOneWidget);
    });

    testWidgets('EmptyView başlığı gösterir', (t) async {
      await t.pumpWidget(wrap(const EmptyView(icon: Icons.inbox, title: 'Henüz kart yok')));
      expect(find.text('Henüz kart yok'), findsOneWidget);
    });

    testWidgets('ErrorView "Tekrar dene" düğmesi geri çağrıyı tetikler', (t) async {
      var retried = 0;
      await t.pumpWidget(wrap(ErrorView(onRetry: () => retried++)));
      await t.tap(find.text(AppStrings.retry));
      expect(retried, 1);
    });
  });

  group('Kart görünümü', () {
    for (final card in [
      SeedData.cards.firstWhere((c) => c.rarity == Rarity.common),
      SeedData.cards.firstWhere((c) => c.rarity == Rarity.epic),
      SeedData.cards.firstWhere((c) => c.rarity == Rarity.legendary),
    ]) {
      testWidgets('${card.rarity.label} kart: ad, nadirlik etiketi ve nadirlik renginde çerçeve', (t) async {
        await t.pumpWidget(wrap(Center(child: GameCardFace(card: card))));
        expect(find.text(card.name), findsOneWidget);
        expect(find.text(card.rarity.label), findsOneWidget);
        final framed = find.byWidgetPredicate((w) {
          if (w is! Container || w.decoration is! BoxDecoration) return false;
          final border = (w.decoration! as BoxDecoration).border;
          return border is Border && border.top.color == card.rarity.color;
        });
        expect(framed, findsOneWidget);
      });
    }
  });

  group('Giriş ekranı (FR-AUTH-03)', () {
    testWidgets('Boş form gönderilince doğrulama hataları görünür, sunucuya gidilmez', (t) async {
      await t.pumpWidget(const ProviderScope(child: MaterialApp(home: LoginScreen())));
      await t.tap(find.text('Giriş Yap'));
      await t.pump();
      expect(find.text('Geçerli bir e-posta gir.'), findsOneWidget);
      expect(find.text('Şifre boş bırakılamaz.'), findsOneWidget);
    });

    testWidgets('Geçersiz e-posta reddedilir', (t) async {
      await t.pumpWidget(const ProviderScope(child: MaterialApp(home: LoginScreen())));
      await t.enterText(find.byType(TextFormField).first, 'mizgin@');
      await t.tap(find.text('Giriş Yap'));
      await t.pump();
      expect(find.text('Geçerli bir e-posta gir.'), findsOneWidget);
    });
  });
}
