import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/models.dart';
import '../../providers/room_providers.dart';

/// S26 – Nasıl Oynanır – docs/07-game-rules.md özeti + aktif karakter rolleri
class RulesScreen extends ConsumerWidget {
  const RulesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roles = ref.watch(gameRolesProvider).value ?? const <GameRole>[];
    final theme = Theme.of(context);
    Widget section(String title, String body) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.secondary)),
              const SizedBox(height: 4),
              Text(body),
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Nasıl Oynanır')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          section('🎯 Amaç',
              'Köylüler vampirleri bulup köyden sürmeye, vampirler ise sayıca köylülere eşit olana kadar avlanmaya çalışır. '
                  'Köy Delisi ise tek başına: gündüz oylamasıyla sürülürse kazanır.'),
          section('🌙 Gece',
              'Herkes gözlerini kapatır. Vampirler bir kurban seçer, Doktor birini korur, Gözcü birinin takımını öğrenir. '
                  'Diğer özel roller de güçlerini kullanır.'),
          section('🗞 Sabah – Mizgin',
              'Anlatıcı gecenin haberini Vampizgin Gazetesi\'nde duyurur. Haberci\'nin imzasız ihbarı da burada yayımlanır.'),
          section('☀️ Gündüz ve Oylama',
              'Köy tartışır ve şüphelendiğini oylar. En çok oyu alan sürülür; eşitlikte kimse sürülmez. Muhtar\'ın oyu iki sayılır.'),
          section('🏆 Ödüller',
              'Oyun sonunda MVP oylanır ve başarılarına göre koleksiyon kartları kazanırsın. Şanslıysan efsanevi Kanlı Ay bile düşebilir!'),
          const Divider(height: 32),
          Text('Karakterler', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          for (final r in roles)
            Card(
              child: ListTile(
                leading: Text(
                  switch (r.team) { Team.vampire => '🧛', Team.neutral => '🃏', Team.village => '🏡' },
                  style: const TextStyle(fontSize: 28),
                ),
                title: Text(r.name + (r.minPlayers > 5 ? '  (${r.minPlayers}+ oyuncu)' : '')),
                subtitle: Text(r.description),
              ),
            ),
        ],
      ),
    );
  }
}
