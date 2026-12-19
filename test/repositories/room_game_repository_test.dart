import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vampizgin/core/errors/app_exception.dart';
import 'package:vampizgin/core/seed/seed_data.dart';
import 'package:vampizgin/core/utils/room_code.dart';
import 'package:vampizgin/game_engine/game_engine.dart' as eng;
import 'package:vampizgin/models/models.dart';
import 'package:vampizgin/repositories/game_repository.dart';
import 'package:vampizgin/repositories/narrator_repository.dart';
import 'package:vampizgin/repositories/room_repository.dart';
import 'package:vampizgin/services/firestore_service.dart';
import 'package:vampizgin/services/seed_service.dart';

import 'test_helpers.dart';

/// Repository testleri (bellek içi Firestore) – prompts/11-testing.md görev 2
/// FR-ROOM-01, 02, 04, 05, 08, 09 · FR-GAME-01, 02, 13 · FR-REWARD-01, 03, 04, 06
void main() {
  late FakeFirebaseFirestore db;
  late FirestoreService fs;
  late FirestoreRoomRepository rooms;

  setUp(() {
    db = FakeFirebaseFirestore();
    fs = FirestoreService(db);
    rooms = FirestoreRoomRepository(fs);
  });

  Future<Room> roomWithPlayers(int n, {int maxPlayers = 12}) async {
    final room = await rooms.createRoom(
      narrator: testUser('nar'),
      settings: RoomSettings(maxPlayers: maxPlayers),
      isPublic: true,
    );
    for (var i = 1; i <= n; i++) {
      await rooms.joinRoom(room, testUser('p$i'));
    }
    return room;
  }

  Future<List<RoomMember>> membersOf(String roomId) async =>
      (await fs.roomMembers(roomId).get()).docs.map(RoomMember.fromDoc).toList();

  group('RoomRepository', () {
    test('FR-ROOM-01/02: oda kurulur, geçerli 6 haneli kod üretilir, durum open', () async {
      final room = await rooms.createRoom(narrator: testUser('nar'), settings: const RoomSettings(), isPublic: true);
      expect(RoomCode.isValid(room.code), isTrue);
      final doc = await fs.rooms.doc(room.id).get();
      expect(doc.data()!['status'], 'open');
      expect(doc.data()!['narratorId'], 'nar');
    });

    test('FR-ROOM-04: kod küçük harfle ve boşlukla yazılsa da oda bulunur', () async {
      final room = await rooms.createRoom(narrator: testUser('nar'), settings: const RoomSettings(), isPublic: true);
      final found = await rooms.findOpenRoomByCode(' ${room.code.toLowerCase()} ');
      expect(found?.id, room.id);
      expect(await rooms.findOpenRoomByCode('ZZZZZZ'), isNull);
    });

    test('FR-ROOM-05: katılım sayacı artar; tekrar katılmak ve anlatıcının katılması sayacı değiştirmez', () async {
      final room = await roomWithPlayers(3);
      await rooms.joinRoom(room, testUser('p1'));
      await rooms.joinRoom(room, testUser('nar'));
      final doc = await fs.rooms.doc(room.id).get();
      expect(doc.data()!['memberCount'], 3);
      expect((await membersOf(room.id)).map((m) => m.uid), unorderedEquals(['p1', 'p2', 'p3']));
    });

    test('Dolu odaya katılım reddedilir', () async {
      final room = await roomWithPlayers(5, maxPlayers: 5);
      await expectLater(rooms.joinRoom(room, testUser('p6')), throwsA(isA<AppException>()));
    });

    test('FR-ROOM-07: ayrılan / atılan oyuncu sayaçtan düşer', () async {
      final room = await roomWithPlayers(3);
      await rooms.leaveRoom(room.id, 'p1');
      await rooms.kickMember(room.id, 'p2');
      final doc = await fs.rooms.doc(room.id).get();
      expect(doc.data()!['memberCount'], 1);
    });
  });

  group('GameRepository.startGame', () {
    setUp(() => SeedService(fs).seedAll());

    test('FR-GAME-01/02, FR-ROOM-08: roller dağıtılır, her oyuncunun gizli rolü var, oda in_game olur', () async {
      final room = await roomWithPlayers(6);
      final gameId = await FirestoreGameRepository(fs)
          .startGame(room: room, members: await membersOf(room.id), gameRoles: SeedData.gameRoles);

      final secrets = (await fs.gameSecrets(gameId).get()).docs.map(GameSecret.fromDoc).toList();
      expect(secrets, hasLength(6));
      final vampires = secrets.where((s) => s.team == Team.vampire).toList();
      expect(vampires, hasLength(eng.RoleDistributor.vampireCount(6)));
      // Vampir olmayanlar müttefik göremez (FR-GAME-02)
      expect(secrets.where((s) => s.team != Team.vampire).every((s) => s.allies.isEmpty), isTrue);

      final game = Game.fromDoc(await fs.games.doc(gameId).get());
      expect(game.phase, GamePhase.roleReveal);
      expect(game.roleCounts.values.fold<int>(0, (a, b) => a + b), 6);
      expect((await fs.rooms.doc(room.id).get()).data()!['status'], 'in_game');

      // FR-GAME-13: olay günlüğü
      final events = (await fs.gameEvents(gameId).get()).docs.map(GameEvent.fromDoc);
      expect(events.map((e) => e.type), contains(GameEventType.gameStarted));
    });

    test('FR-ROOM-08: 5 oyuncudan az iken oyun başlamaz', () async {
      final room = await roomWithPlayers(4);
      final members = await membersOf(room.id);
      await expectLater(
        FirestoreGameRepository(fs).startGame(room: room, members: members, gameRoles: SeedData.gameRoles),
        throwsA(isA<AppException>()),
      );
    });
  });

  group('NarratorRepository', () {
    late String gameId;
    late Room room;

    setUp(() async {
      await SeedService(fs).seedAll();
      room = await roomWithPlayers(5);
      for (var i = 1; i <= 5; i++) {
        await fs.userStats.doc('p$i').set(UserStats(uid: 'p$i', displayName: 'P$i', avatarId: 'avatar_1').toMap());
      }
      gameId = await FirestoreGameRepository(fs)
          .startGame(room: room, members: await membersOf(room.id), gameRoles: SeedData.gameRoles);
    });

    Future<Game> game() async => Game.fromDoc(await fs.games.doc(gameId).get());

    test('Faz geçişleri: rol gösterimi → gece (1. gün) → gündüz → oylama → gece (2. gün)', () async {
      final n = NarratorRepository(fs);
      await n.startNight(await game());
      expect((await game()).phase, GamePhase.night);
      expect((await game()).dayNumber, 1);
      await n.startDay(await game());
      expect((await game()).phase, GamePhase.day);
      await n.startVoting(await game());
      expect((await game()).phase, GamePhase.voting);
      await n.startNight(await game());
      expect((await game()).phase, GamePhase.night);
      expect((await game()).dayNumber, 2);
    });

    test('FR-REWARD-01/03/04/06, FR-ROOM-09: ödüller dağıtılır, oda yeniden açılır', () async {
      await fs.games.doc(gameId).update({'winnerTeam': 'village', 'phase': 'mvp_voting'});
      final snapshot = GameSnapshot(
        game: await game(),
        players: (await fs.gamePlayers(gameId).get()).docs.map(GamePlayer.fromDoc).toList(),
        secrets: (await fs.gameSecrets(gameId).get()).docs.map(GameSecret.fromDoc).toList(),
        roles: {for (final r in SeedData.gameRoles) r.key: r},
        events: (await fs.gameEvents(gameId).get()).docs.map(GameEvent.fromDoc).toList(),
      );
      await NarratorRepository(fs).distributeRewards(snapshot, const []);

      final g = await game();
      expect(g.status, GameStatus.finished);
      expect(g.rewardsDistributed, isTrue);
      expect((await fs.rooms.doc(room.id).get()).data()!['status'], 'open');

      for (final s in snapshot.secrets) {
        final cards = {for (final d in (await fs.userCards(s.uid).get()).docs) d.id};
        expect(cards, contains('village_square'), reason: 'katılım kartı herkese');
        if (s.team == Team.village) expect(cards, contains('dawn_keepers'), reason: 'köy kazandı');
        if (s.team == Team.vampire) expect(cards, isNot(contains('dawn_keepers')));

        final stats = UserStats.fromDoc(await fs.userStats.doc(s.uid).get());
        expect(stats.gamesPlayed, 1);
        expect(stats.xp, greaterThan(0));
        expect(stats.wins, s.team == Team.village ? 1 : 0);
        expect((await fs.notifications(s.uid).get()).docs, isNotEmpty);
      }

      // İkinci çağrı hiçbir şeyi iki kez vermez
      await NarratorRepository(fs).distributeRewards(snapshot.copyWithGame(await game()), const []);
      final stats = UserStats.fromDoc(await fs.userStats.doc('p1').get());
      expect(stats.gamesPlayed, 1);
    });
  });
}

extension on GameSnapshot {
  GameSnapshot copyWithGame(Game g) =>
      GameSnapshot(game: g, players: players, secrets: secrets, roles: roles, events: events);
}
