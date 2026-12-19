import 'package:flutter_test/flutter_test.dart';
import 'package:vampizgin/core/utils/chat_rules.dart';
import 'package:vampizgin/models/models.dart';

/// Oyun içi sohbet kanalları – FR-GAME-10, FR-GAME-11, FR-GAME-17 (prompts/12-game-chat.md)
void main() {
  Game game(GamePhase phase, {bool vampireChat = true}) => Game(
        id: 'g1', roomId: 'r1', narratorId: 'nar', status: GameStatus.active, phase: phase,
        settings: RoomSettings(vampireChat: vampireChat),
        playerIds: const ['a', 'b', 'c'], aliveIds: const ['a', 'b'],
      );

  bool write(ChatChannel c, GamePhase p, {bool alive = true, Team team = Team.village, bool narrator = false}) =>
      ChatRules.canWrite(channel: c, game: game(p), isNarrator: narrator, isAlive: alive, team: team);

  group('Okunabilen kanallar', () {
    test('Canlı köylü yalnızca köy meydanını görür', () {
      expect(ChatRules.readable(game: game(GamePhase.day), isNarrator: false, isAlive: true, team: Team.village),
          [ChatChannel.public]);
    });
    test('Vampir fısıltıyı da görür; ayar kapalıysa görmez', () {
      expect(ChatRules.readable(game: game(GamePhase.night), isNarrator: false, isAlive: true, team: Team.vampire),
          contains(ChatChannel.vampire));
      expect(
          ChatRules.readable(
              game: game(GamePhase.night, vampireChat: false), isNarrator: false, isAlive: true, team: Team.vampire),
          isNot(contains(ChatChannel.vampire)));
    });
    test('Ölü oyuncu mezarlığı görür', () {
      expect(ChatRules.readable(game: game(GamePhase.day), isNarrator: false, isAlive: false, team: Team.village),
          containsAll([ChatChannel.public, ChatChannel.dead]));
    });
    test('Anlatıcı tüm kanalları okur ama yazamaz', () {
      expect(ChatRules.readable(game: game(GamePhase.day), isNarrator: true, isAlive: false, team: null),
          ChatChannel.values);
      expect(write(ChatChannel.public, GamePhase.day, narrator: true), isFalse);
    });
  });

  group('Yazma', () {
    test('FR-GAME-11: köy meydanı sabah, gündüz ve oylamada açık; gece kapalı', () {
      expect(write(ChatChannel.public, GamePhase.morning), isTrue);
      expect(write(ChatChannel.public, GamePhase.day), isTrue);
      expect(write(ChatChannel.public, GamePhase.voting), isTrue);
      expect(write(ChatChannel.public, GamePhase.night), isFalse);
    });
    test('Ölüler köy meydanına yazamaz, mezarlığa yazar', () {
      expect(write(ChatChannel.public, GamePhase.day, alive: false), isFalse);
      expect(write(ChatChannel.dead, GamePhase.day, alive: false), isTrue);
      expect(write(ChatChannel.dead, GamePhase.day), isFalse, reason: 'canlılar mezarlığa yazamaz');
    });
    test('FR-GAME-10: vampir yalnızca gece fısıldar', () {
      expect(write(ChatChannel.vampire, GamePhase.night, team: Team.vampire), isTrue);
      expect(write(ChatChannel.vampire, GamePhase.day, team: Team.vampire), isFalse);
      expect(write(ChatChannel.vampire, GamePhase.night), isFalse, reason: 'köylü');
    });
    test('Oyun bitince sohbet kapanır', () {
      expect(write(ChatChannel.dead, GamePhase.finished, alive: false), isFalse);
      expect(write(ChatChannel.public, GamePhase.mvpVoting), isFalse);
    });
  });
}
