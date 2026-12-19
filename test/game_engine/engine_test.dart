// Oyun motoru testleri – docs/modules/game-engine.md §9 (T-GE-01 … T-GE-25)
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vampizgin/game_engine/game_engine.dart';

import 'fixtures.dart';

void main() {
  const distributor = RoleDistributor();
  const night = NightResolver();
  const votes = VoteResolver();
  const win = WinChecker();
  const hunter = HunterRule();
  const narrator = MizginNarrator();

  List<String> ids(int n) => [for (var i = 1; i <= n; i++) 'p$i'];

  group('Rol dağıtımı', () {
    test('T-GE-01 8 oyuncu, doktor+gözcü → 2 vampir, 1 doktor, 1 gözcü, 4 köylü', () {
      final a = distributor.distribute(
        playerIds: ids(8), enabledRoleKeys: ['doctor', 'seer'], roles: roles, rng: Random(1));
      final counts = <String, int>{};
      for (final x in a.values) {
        counts[x.roleKey] = (counts[x.roleKey] ?? 0) + 1;
      }
      expect(a.length, 8);
      expect(counts, {'vampire': 2, 'doctor': 1, 'seer': 1, 'villager': 4});
    });

    test('T-GE-02 aynı tohum → aynı dağıtım', () {
      Map<String, String> run(int seed) => distributor
          .distribute(playerIds: ids(10), enabledRoleKeys: ['doctor', 'seer', 'hunter'], roles: roles, rng: Random(seed))
          .map((k, v) => MapEntry(k, v.roleKey));
      expect(run(42), run(42));
    });

    test('Vampirler birbirini tanır, köylülerin müttefiki yok (FR-GAME-02)', () {
      final a = distributor.distribute(playerIds: ids(12), enabledRoleKeys: const [], roles: roles, rng: Random(3));
      final vamps = a.values.where((x) => x.side == Side.vampire).toList();
      expect(vamps.length, 3);
      for (final v in vamps) {
        expect(v.allies.toSet(), vamps.map((x) => x.playerId).where((id) => id != v.playerId).toSet());
      }
      expect(a.values.where((x) => x.side == Side.village).every((x) => x.allies.isEmpty), isTrue);
    });

    test('Sarhoş Köylü kendini Gözcü görür', () {
      final a = distributor.distribute(playerIds: ids(8), enabledRoleKeys: ['drunk'], roles: roles, rng: Random(5));
      final drunk = a.values.singleWhere((x) => x.roleKey == 'drunk');
      expect(drunk.displayRoleKey, 'seer');
    });

    test('Oyuncu sayısına uymayan roller atlanır, geçersiz sayı reddedilir', () {
      final a = distributor.distribute(
          playerIds: ids(6), enabledRoleKeys: ['doctor', 'gravedigger', 'jester'], roles: roles, rng: Random(1));
      expect(a.values.map((x) => x.roleKey), isNot(contains('gravedigger'))); // min 12
      expect(a.values.map((x) => x.roleKey), isNot(contains('jester'))); // min 8
      expect(RoleDistributor.validate(4, const [], roles), isNotNull);
      expect(RoleDistributor.validate(17, const [], roles), isNotNull);
      expect(() => distributor.distribute(playerIds: ids(4), enabledRoleKeys: const [], roles: roles, rng: Random(1)),
          throwsArgumentError);
    });

    test('T-GE-25 10 oyuncu + Vampir Lordu → 2 vampir tarafı, biri Lord', () {
      final a = distributor.distribute(
          playerIds: ids(10), enabledRoleKeys: ['vampire_lord'], roles: roles, rng: Random(7));
      final vampSide = a.values.where((x) => x.side == Side.vampire).map((x) => x.roleKey).toList()..sort();
      expect(vampSide, ['vampire', 'vampire_lord']);
    });

    test('Haberci kullanım hakkıyla başlar', () {
      final a = distributor.distribute(playerIds: ids(8), enabledRoleKeys: ['herald'], roles: roles, rng: Random(2));
      expect(a.values.singleWhere((x) => x.roleKey == 'herald').actionUsesLeft, 1);
    });
  });

  group('Gece çözümleme', () {
    final base = [p('v', 'vampire'), p('d', 'doctor'), p('a', 'villager'), p('b', 'villager'), p('s', 'seer')];

    test('T-GE-03 vampir A\'yı ısırır, doktor A\'yı korur → kimse ölmez', () {
      final r = night.resolve(players: base, rng: Random(1), actions: [
        act('v', ActionKind.bite, 'a'),
        act('d', ActionKind.protect, 'a'),
      ]);
      expect(r.victimId, isNull);
      expect(r.savedId, 'a');
    });

    test('T-GE-04 vampir A\'yı ısırır, doktor B\'yi korur → A ölür', () {
      final r = night.resolve(players: base, rng: Random(1), actions: [
        act('v', ActionKind.bite, 'a'),
        act('d', ActionKind.protect, 'b'),
      ]);
      expect(r.victimId, 'a');
      expect(r.updatedPlayers['a']!.alive, isFalse);
      expect(r.updatedPlayers['d']!.doctorLastProtectedId, 'b');
    });

    test('T-GE-05 iki vampir farklı hedef, eşit → anlatıcı kararı', () {
      final players = [...base, p('v2', 'vampire')];
      final actions = [act('v', ActionKind.bite, 'a'), act('v2', ActionKind.bite, 'b')];
      final r = night.resolve(players: players, actions: actions, rng: Random(1));
      expect(r.needsNarratorDecision, isTrue);
      expect(r.tieCandidates, ['a', 'b']);
      final r2 = night.resolve(players: players, actions: actions, rng: Random(1), narratorChoice: 'b');
      expect(r2.victimId, 'b');
    });

    test('T-GE-06 doktor aynı kişiyi üst üste koruyamaz', () {
      final players = [p('v', 'vampire'), p('d', 'doctor', lastProtected: 'a'), p('a', 'villager'), p('b', 'villager'), p('c', 'villager')];
      final r = night.resolve(players: players, rng: Random(1), actions: [
        act('v', ActionKind.bite, 'a'),
        act('d', ActionKind.protect, 'a'),
      ]);
      expect(r.victimId, 'a');
    });

    test('Doktor kendini yalnızca bir kez koruyabilir', () {
      final players = [p('v', 'vampire'), p('d', 'doctor', selfUsed: true), p('a', 'villager'), p('b', 'villager'), p('c', 'villager')];
      final r = night.resolve(players: players, rng: Random(1), actions: [
        act('v', ActionKind.bite, 'd'),
        act('d', ActionKind.protect, 'd'),
      ]);
      expect(r.victimId, 'd');
    });

    test('Gözcü vampiri doğru görür', () {
      final r = night.resolve(players: base, rng: Random(1), actions: [act('s', ActionKind.inspect, 'v')]);
      expect(r.privateResults['s']!.result, 'vampire');
    });

    test('T-GE-07 Sarhoş Köylü sonuçları ~%50 yanlış', () {
      final players = [p('v', 'vampire'), p('x', 'drunk'), p('a', 'villager'), p('b', 'villager'), p('c', 'villager')];
      var wrong = 0;
      final rng = Random(2026);
      for (var i = 0; i < 400; i++) {
        final r = night.resolve(players: players, rng: rng, actions: [act('x', ActionKind.inspect, 'v')]);
        if (r.privateResults['x']!.result != 'vampire') wrong++;
      }
      expect(wrong, inInclusiveRange(120, 280));
    });

    test('Ölü oyuncunun aksiyonu ve rolüne uymayan aksiyon yok sayılır', () {
      final players = [p('v', 'vampire', alive: false), p('a', 'villager'), p('b', 'villager'), p('c', 'villager'), p('d', 'villager')];
      final r = night.resolve(players: players, rng: Random(1), actions: [
        act('v', ActionKind.bite, 'a'),
        act('b', ActionKind.bite, 'c'), // köylü ısıramaz
      ]);
      expect(r.victimId, isNull);
    });

    test('T-GE-13 Mezar Kazıcı, ölü yokken → sonuç yok', () {
      final players = [...base, p('g', 'gravedigger')];
      final r = night.resolve(players: players, rng: Random(1), actions: [act('g', ActionKind.dig, 'a')]);
      expect(r.privateResults.containsKey('g'), isFalse);
    });

    test('T-GE-20 Gözcü Vampir Lordunu "köy" görür', () {
      final players = [p('l', 'vampire_lord'), p('s', 'seer'), p('a', 'villager'), p('b', 'villager'), p('c', 'villager')];
      final r = night.resolve(players: players, rng: Random(1), actions: [act('s', ActionKind.inspect, 'l')]);
      expect(r.privateResults['s']!.result, 'village');
      expect(r.inspectedLordIds, {'l'});
    });

    test('T-GE-21 Mezar Kazıcı ölü Vampir Lordunun gerçek rolünü öğrenir', () {
      final players = [p('l', 'vampire_lord', alive: false), p('g', 'gravedigger'), p('v', 'vampire'), p('a', 'villager'), p('b', 'villager')];
      final r = night.resolve(players: players, rng: Random(1), actions: [act('g', ActionKind.dig, 'l')]);
      expect(r.privateResults['g']!.result, 'vampire_lord');
    });

    test('T-GE-22 Haberci notu yayımlanır, hakkı biter', () {
      final players = [...base, p('h', 'herald', uses: 1)];
      final r = night.resolve(players: players, rng: Random(1), actions: [
        act('h', ActionKind.heraldNote, 'v', 'Değirmenin orada gördüm!'),
      ]);
      expect(r.heraldNote!.text, 'Değirmenin orada gördüm!');
      expect(r.heraldNote!.targetId, 'v');
      expect(r.updatedPlayers['h']!.actionUsesLeft, 0);
    });

    test('T-GE-23 Haberci hakkı bitmişken not yayımlanmaz', () {
      final players = [...base, p('h', 'herald', uses: 0)];
      final r = night.resolve(players: players, rng: Random(1), actions: [act('h', ActionKind.heraldNote, 'v', 'Tekrar!')]);
      expect(r.heraldNote, isNull);
    });

    test('T-GE-24 Haberci not yazdığı gece ısırılırsa not yine yayımlanır', () {
      final players = [...base, p('h', 'herald', uses: 1)];
      final r = night.resolve(players: players, rng: Random(1), actions: [
        act('v', ActionKind.bite, 'h'),
        act('h', ActionKind.heraldNote, 'v', 'Son mektubum'),
      ]);
      expect(r.victimId, 'h');
      expect(r.heraldNote?.text, 'Son mektubum');
    });

    test('Ölen Avcı sabah atış hakkı kazanır', () {
      final players = [...base, p('hu', 'hunter')];
      final byId = {for (final x in players) x.id: x};
      final r = night.resolve(players: players, rng: Random(1), actions: [act('v', ActionKind.bite, 'hu')]);
      expect(r.hunterPendingId(byId), 'hu');
    });
  });

  group('Oylama', () {
    test('T-GE-08 3-3 eşitlik → kimse elenmez', () {
      final players = [for (final id in ['a', 'b', 'c', 'd', 'e', 'f']) p(id, 'villager')];
      final r = votes.resolve(players: players, votes: {'a': 'e', 'b': 'e', 'c': 'e', 'd': 'f', 'e': 'f', 'f': 'a'});
      // e:3, f:2, a:1 → e elenir; eşitlik senaryosu:
      expect(r.eliminatedId, 'e');
      final tie = votes.resolve(players: players, votes: {'a': 'e', 'b': 'e', 'c': 'e', 'd': 'f', 'e': 'f', 'f': 'f'});
      expect(tie.eliminatedId, isNull);
      expect(tie.isTie, isTrue);
    });

    test('T-GE-09 Muhtarın oyu 2 sayılır', () {
      final players = [p('m', 'mukhtar'), p('a', 'villager'), p('b', 'villager'), p('c', 'villager')];
      final r = votes.resolve(players: players, votes: {'m': 'a', 'b': 'c'});
      expect(r.weightedTally, {'a': 2, 'c': 1});
      expect(r.rawCounts, {'a': 1, 'c': 1});
      expect(r.eliminatedId, 'a');
    });

    test('Herkes pas → kimse elenmez; ölünün oyu sayılmaz', () {
      final players = [p('a', 'villager'), p('b', 'villager', alive: false), p('c', 'villager')];
      expect(votes.resolve(players: players, votes: {'a': null, 'c': null}).eliminatedId, isNull);
      expect(votes.resolve(players: players, votes: {'b': 'a'}).eliminatedId, isNull);
    });

    test('MVP: kendine oy geçersiz, eşitlikte hepsi', () {
      expect(votes.resolveMvp({'a': 'b', 'b': 'a', 'c': 'c'}), ['a', 'b']);
      expect(votes.resolveMvp({'a': 'c', 'b': 'c', 'c': 'a'}), ['c']);
    });
  });

  group('Kazanma kontrolü', () {
    test('T-GE-10 2 vampir, 2 köylü → vampirler kazanır', () {
      expect(win.check([p('v1', 'vampire'), p('v2', 'vampire'), p('a', 'villager'), p('b', 'villager')]), Winner.vampire);
    });

    test('T-GE-11 son vampir elendi → köy kazanır', () {
      expect(win.check([p('v1', 'vampire', alive: false), p('a', 'villager'), p('b', 'villager')]), Winner.village);
    });

    test('Oyun devam ediyor → null', () {
      expect(win.check([p('v', 'vampire'), p('a', 'villager'), p('b', 'villager')]), isNull);
    });

    test('T-GE-12 Avcı oylamayla elenir, vampiri vurur → iki ölüm, sonra köy kazanır', () {
      var players = [p('hu', 'hunter'), p('v', 'vampire'), p('a', 'villager'), p('b', 'villager'), p('c', 'villager')];
      final r = votes.resolve(players: players, votes: {'v': 'hu', 'a': 'hu', 'b': 'hu'});
      expect(r.eliminatedId, 'hu');
      final shot = hunter.resolveShot(players: players, hunterId: 'hu', targetId: 'v');
      expect(shot, 'v');
      players = [for (final x in players) (x.id == 'hu' || x.id == shot) ? x.copyWith(alive: false) : x];
      expect(win.check(players, votedOutId: 'hu'), Winner.village);
    });

    test('T-GE-15 Köy Delisi oylamayla elenir → Köy Delisi kazanır', () {
      final players = [p('j', 'jester', alive: false), p('v', 'vampire'), p('a', 'villager'), p('b', 'villager')];
      expect(win.check(players, votedOutId: 'j'), Winner.jester);
    });

    test('T-GE-16 Köy Delisi ve X oylamada eşit → kimse elenmez', () {
      final players = [p('j', 'jester'), p('x', 'villager'), p('a', 'villager'), p('b', 'villager')];
      final r = votes.resolve(players: players, votes: {'a': 'j', 'b': 'x'});
      expect(r.eliminatedId, isNull);
    });

    test('T-GE-17 son vampir elenir, Köy Delisi hayatta → köy kazanır', () {
      final players = [p('v', 'vampire', alive: false), p('j', 'jester'), p('a', 'villager')];
      expect(win.check(players, votedOutId: 'v'), Winner.village);
    });

    test('T-GE-18 vampirler Köy Delisini ısırır → ölür, oyun devam eder', () {
      final players = [p('v', 'vampire'), p('j', 'jester'), p('a', 'villager'), p('b', 'villager'), p('c', 'villager')];
      final r = night.resolve(players: players, rng: Random(1), actions: [act('v', ActionKind.bite, 'j')]);
      expect(r.victimId, 'j');
      final after = [for (final x in players) r.updatedPlayers[x.id] ?? x];
      expect(win.check(after), isNull);
    });

    test('T-GE-19 2 vampir, 1 köylü + 1 Köy Delisi → vampirler kazanır', () {
      final players = [p('v1', 'vampire'), p('v2', 'vampire_lord'), p('a', 'villager'), p('j', 'jester')];
      expect(win.check(players), Winner.vampire);
    });
  });

  group('Mizgin duyuruları', () {
    test('T-GE-14 isim yerleşir, boş şablon kalmaz', () {
      final names = {'a': 'Ayşe'};
      for (var seed = 0; seed < 20; seed++) {
        final death = narrator.morningText(const NightResult(victimId: 'a'), names, Random(seed));
        expect(death, contains('Ayşe'));
        expect(death, isNot(contains('{')));
        expect(narrator.morningText(const NightResult(savedId: 'a'), names, Random(seed)), isNot(contains('{')));
        expect(narrator.morningText(const NightResult(), names, Random(seed)), isNot(contains('{')));
        expect(narrator.voteText(const VoteResult(weightedTally: {}, rawCounts: {}, eliminatedId: 'a'), names, Random(seed)),
            contains('Ayşe'));
      }
      expect(narrator.heraldText('Gördüm!', 'Ali'), allOf(contains('OKUR İHBARI'), contains('Ali')));
    });
  });

  test('Motor saf Dart: Flutter/Firebase importu yok (docs/03 §4.2)', () {
    for (final f in Directory('lib/game_engine').listSync().whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      final forbidden = RegExp(r"^import\s+'package:(flutter|firebase\w*|cloud_firestore)/", multiLine: true);
      expect(forbidden.hasMatch(f.readAsStringSync()), isFalse, reason: f.path);
    }
  });
}
