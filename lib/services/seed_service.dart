import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_exception.dart';
import '../core/seed/seed_data.dart';
import 'firestore_service.dart';

/// Başlangıç verisini Firestore'a yazar – docs/04-database-design.md §6
///
/// Yönetim panelindeki (S27) "Başlangıç verisini yükle" butonu çağırır.
/// Güvenlik kuralları gereği yalnızca admin çalıştırabilir (bkz. prompts/03-security-rules.md).
/// Toplam ~54 yazma → tek batch (limit 500).
class SeedService {
  SeedService(this.fs);

  final FirestoreService fs;

  /// Roller koleksiyonu boşsa seed gerekir.
  Future<bool> needsSeed() => guard(() async {
        final snap = await fs.roles.limit(1).get();
        return snap.docs.isEmpty;
      });

  /// Tüm başlangıç verisini yazar. Var olan dokümanların üzerine yazar (idempotent).
  Future<void> seedAll({DateTime? now}) => guard(() async {
        final b = fs.batch();

        for (final p in SeedData.permissions) {
          b.set(fs.permissions.doc(p.key), p.toMap());
        }
        for (final r in SeedData.roles) {
          b.set(fs.roles.doc(r.key), r.toMap());
        }
        for (final g in SeedData.gameRoles) {
          b.set(fs.gameRoles.doc(g.key), g.toMap());
        }
        b.set(fs.cardSets.doc(SeedData.cardSet.id), SeedData.cardSet.toMap());
        for (final c in SeedData.cards) {
          b.set(fs.cards.doc(c.id), c.toMap());
        }
        for (final a in SeedData.achievements) {
          b.set(fs.achievements.doc(a.key), a.toMap());
        }
        final season = SeedData.firstSeason(now ?? DateTime.now());
        b.set(fs.seasons.doc(season.id), season.toMap());

        await b.commit();
      });
}

final seedServiceProvider =
    Provider<SeedService>((ref) => SeedService(ref.watch(firestoreServiceProvider)));
