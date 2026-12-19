// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vampizgin/models/models.dart';

void main() {
  group('Model gidiş-dönüş (fromMap → toMap)', () {
    test('UserSettings', () {
      final map = <String, dynamic>{'theme': 'test_theme', 'sound': true, 'vibration': true};
      expect(UserSettings.fromMap(map).toMap(), map);
    });
    test('RoomSettings', () {
      final map = <String, dynamic>{'maxPlayers': 3, 'enabledRoleIds': ['a', 'b'], 'nightSeconds': 5, 'daySeconds': 6, 'voteSeconds': 7, 'revealRoleOnDeath': true, 'vampireChat': true};
      expect(RoomSettings.fromMap(map).toMap(), map);
    });
    test('AppUser (users/{uid})', () {
      final map = <String, dynamic>{'uid': 'test_uid', 'email': 'test_email', 'username': 'test_username', 'displayName': 'test_displayName', 'avatarId': 'test_avatarId', 'bio': 'test_bio', 'role': 'spectator', 'status': 'suspended', 'suspendedUntil': Timestamp.fromMillisecondsSinceEpoch(1767225608000), 'showcaseCardId': 'test_showcaseCardId', 'settings': {'theme': 'test_theme', 'sound': true, 'vibration': true}, 'createdAt': Timestamp.fromMillisecondsSinceEpoch(1767225611000), 'updatedAt': Timestamp.fromMillisecondsSinceEpoch(1767225612000)};
      final model = AppUser.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
    });
    test('RoleDef (roles/{roleId})', () {
      final map = <String, dynamic>{'key': 'test_key', 'name': 'test_name', 'description': 'test_description', 'permissions': ['a', 'b'], 'priority': 7, 'isSystem': true};
      final model = RoleDef.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
    });
    test('PermissionDef (permissions/{permissionId})', () {
      final map = <String, dynamic>{'key': 'test_key', 'module': 'test_module', 'action': 'manage', 'description': 'test_description'};
      final model = PermissionDef.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
    });
    test('GameRole (game_roles/{gameRoleId})', () {
      final map = <String, dynamic>{'key': 'test_key', 'name': 'test_name', 'team': 'neutral', 'appearsAsTeam': 'neutral', 'winCondition': 'voted_out', 'nightAction': 'hunter_shot', 'actionUses': 9, 'displayAsRoleId': 'test_displayAsRoleId', 'voteWeight': 11, 'isPublic': true, 'description': 'test_description', 'imageAsset': 'test_imageAsset', 'minPlayers': 15, 'isActive': true, 'createdBy': 'test_createdBy', 'createdAt': Timestamp.fromMillisecondsSinceEpoch(1767225615000), 'updatedAt': Timestamp.fromMillisecondsSinceEpoch(1767225616000)};
      final model = GameRole.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
    });
    test('Room (rooms/{roomId})', () {
      final map = <String, dynamic>{'code': 'test_code', 'narratorId': 'test_narratorId', 'narratorName': 'test_narratorName', 'status': 'closed', 'isPublic': true, 'settings': {'maxPlayers': 3, 'enabledRoleIds': ['a', 'b'], 'nightSeconds': 5, 'daySeconds': 6, 'voteSeconds': 7, 'revealRoleOnDeath': true, 'vampireChat': true}, 'memberCount': 9, 'currentGameId': 'test_currentGameId', 'createdAt': Timestamp.fromMillisecondsSinceEpoch(1767225608000), 'updatedAt': Timestamp.fromMillisecondsSinceEpoch(1767225609000)};
      final model = Room.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
      expect(model.id, 'doc-1');
    });
    test('RoomMember (rooms/{roomId}/members/{uid})', () {
      final map = <String, dynamic>{'uid': 'test_uid', 'displayName': 'test_displayName', 'avatarId': 'test_avatarId', 'isReady': true, 'joinedAt': Timestamp.fromMillisecondsSinceEpoch(1767225604000)};
      final model = RoomMember.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
    });
    test('Game (games/{gameId})', () {
      final map = <String, dynamic>{'roomId': 'test_roomId', 'narratorId': 'test_narratorId', 'status': 'abandoned', 'phase': 'finished', 'dayNumber': 7, 'phaseEndsAt': Timestamp.fromMillisecondsSinceEpoch(1767225605000), 'settings': {'maxPlayers': 3, 'enabledRoleIds': ['a', 'b'], 'nightSeconds': 5, 'daySeconds': 6, 'voteSeconds': 7, 'revealRoleOnDeath': true, 'vampireChat': true}, 'playerIds': ['a', 'b'], 'aliveIds': ['a', 'b'], 'roleCounts': {'vampire': 2, 'doctor': 1}, 'winnerTeam': 'jester', 'mvpIds': ['a', 'b'], 'rewardsDistributed': true, 'seasonId': 'test_seasonId', 'startedAt': Timestamp.fromMillisecondsSinceEpoch(1767225614000), 'finishedAt': Timestamp.fromMillisecondsSinceEpoch(1767225615000)};
      final model = Game.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
      expect(model.id, 'doc-1');
    });
    test('GamePlayer (games/{gameId}/players/{uid})', () {
      final map = <String, dynamic>{'uid': 'test_uid', 'displayName': 'test_displayName', 'avatarId': 'test_avatarId', 'isAlive': true, 'diedOnDay': 7, 'deathCause': 'left', 'revealedRoleId': 'test_revealedRoleId', 'hasSeenRole': true, 'receivedVotesTotal': 11};
      final model = GamePlayer.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
    });
    test('GameSecret (games/{gameId}/secrets/{uid} (GİZLİ))', () {
      final map = <String, dynamic>{'uid': 'test_uid', 'gameRoleId': 'test_gameRoleId', 'displayRoleId': 'test_displayRoleId', 'team': 'neutral', 'allies': ['a', 'b'], 'privateResults': [{'k': 'v', 'n': 1}], 'doctorLastProtectedId': 'test_doctorLastProtectedId', 'doctorSelfProtectUsed': true, 'actionUsesLeft': 11, 'wasInspectedBySeer': true};
      final model = GameSecret.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
    });
    test('NightAction (games/{gameId}/night_actions/{day_uid})', () {
      final map = <String, dynamic>{'dayNumber': 3, 'actorId': 'test_actorId', 'actionType': 'hunter_shot', 'targetId': 'test_targetId', 'text': 'test_text', 'createdAt': Timestamp.fromMillisecondsSinceEpoch(1767225605000)};
      final model = NightAction.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
      expect(model.id, 'doc-1');
    });
    test('Vote (games/{gameId}/votes/{day_uid})', () {
      final map = <String, dynamic>{'dayNumber': 3, 'voterId': 'test_voterId', 'targetId': 'test_targetId', 'weight': 6, 'createdAt': Timestamp.fromMillisecondsSinceEpoch(1767225604000)};
      final model = Vote.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
      expect(model.id, 'doc-1');
    });
    test('GameEvent (games/{gameId}/events/{eventId})', () {
      final map = <String, dynamic>{'dayNumber': 3, 'phase': 'finished', 'type': 'game_over', 'text': 'test_text', 'data': {'k': 'v', 'n': 1}, 'createdAt': Timestamp.fromMillisecondsSinceEpoch(1767225605000)};
      final model = GameEvent.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
      expect(model.id, 'doc-1');
    });
    test('ChatMessage (games/{gameId}/messages/{messageId})', () {
      final map = <String, dynamic>{'channel': 'dead', 'senderId': 'test_senderId', 'senderName': 'test_senderName', 'text': 'test_text', 'createdAt': Timestamp.fromMillisecondsSinceEpoch(1767225604000)};
      final model = ChatMessage.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
      expect(model.id, 'doc-1');
    });
    test('MvpVote (games/{gameId}/mvp_votes/{uid})', () {
      final map = <String, dynamic>{'voterId': 'test_voterId', 'targetId': 'test_targetId', 'createdAt': Timestamp.fromMillisecondsSinceEpoch(1767225602000)};
      final model = MvpVote.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
    });
    test('CardSet (card_sets/{setId})', () {
      final map = <String, dynamic>{'name': 'test_name', 'description': 'test_description', 'coverAsset': 'test_coverAsset', 'cardCount': 6, 'rewardAchievementId': 'test_rewardAchievementId', 'isActive': true, 'createdBy': 'test_createdBy', 'createdAt': Timestamp.fromMillisecondsSinceEpoch(1767225607000), 'updatedAt': Timestamp.fromMillisecondsSinceEpoch(1767225608000)};
      final model = CardSet.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
      expect(model.id, 'doc-1');
    });
    test('GameCard (cards/{cardId})', () {
      final map = <String, dynamic>{'name': 'test_name', 'lore': 'test_lore', 'setId': 'test_setId', 'rarity': 'legendary', 'awardRule': 'lucky_drop', 'dropChance': 0.25, 'imageAsset': 'test_imageAsset', 'relatedGameRoleId': 'test_relatedGameRoleId', 'isActive': true, 'createdBy': 'test_createdBy', 'createdAt': Timestamp.fromMillisecondsSinceEpoch(1767225610000), 'updatedAt': Timestamp.fromMillisecondsSinceEpoch(1767225611000)};
      final model = GameCard.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
      expect(model.id, 'doc-1');
    });
    test('UserCard (users/{uid}/cards/{cardId})', () {
      final map = <String, dynamic>{'cardId': 'test_cardId', 'count': 4, 'firstEarnedAt': Timestamp.fromMillisecondsSinceEpoch(1767225602000), 'lastEarnedAt': Timestamp.fromMillisecondsSinceEpoch(1767225603000), 'lastGameId': 'test_lastGameId', 'isNew': true};
      final model = UserCard.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
    });
    test('Achievement (achievements/{achievementId})', () {
      final map = <String, dynamic>{'key': 'test_key', 'name': 'test_name', 'description': 'test_description', 'conditionType': 'mvp_count', 'conditionValue': 7, 'conditionRoleId': 'test_conditionRoleId', 'xpReward': 9, 'iconAsset': 'test_iconAsset', 'isActive': true};
      final model = Achievement.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
    });
    test('UserAchievement (users/{uid}/achievements/{achievementId})', () {
      final map = <String, dynamic>{'achievementId': 'test_achievementId', 'earnedAt': Timestamp.fromMillisecondsSinceEpoch(1767225601000), 'gameId': 'test_gameId'};
      final model = UserAchievement.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
    });
    test('UserStats (user_stats/{uid})', () {
      final map = <String, dynamic>{'uid': 'test_uid', 'displayName': 'test_displayName', 'avatarId': 'test_avatarId', 'xp': 6, 'level': 7, 'title': 'test_title', 'gamesPlayed': 9, 'wins': 10, 'losses': 11, 'winsByRole': {'vampire': 2, 'doctor': 1}, 'mvpCount': 13, 'seasonId': 'test_seasonId', 'seasonXp': 15, 'seasonWins': 16, 'lastGameId': 'test_lastGameId', 'updatedAt': Timestamp.fromMillisecondsSinceEpoch(1767225615000)};
      final model = UserStats.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
    });
    test('Season (seasons/{seasonId})', () {
      final map = <String, dynamic>{'name': 'test_name', 'startsAt': Timestamp.fromMillisecondsSinceEpoch(1767225601000), 'endsAt': Timestamp.fromMillisecondsSinceEpoch(1767225602000), 'status': 'ended', 'topPlayers': [{'k': 'v', 'n': 1}]};
      final model = Season.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
      expect(model.id, 'doc-1');
    });
    test('Friendship (friendships/{uidA_uidB})', () {
      final map = <String, dynamic>{'userIds': ['a', 'b'], 'requesterId': 'test_requesterId', 'status': 'rejected', 'createdAt': Timestamp.fromMillisecondsSinceEpoch(1767225603000), 'updatedAt': Timestamp.fromMillisecondsSinceEpoch(1767225604000)};
      final model = Friendship.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
      expect(model.id, 'doc-1');
    });
    test('AppNotification (users/{uid}/notifications/{notificationId})', () {
      final map = <String, dynamic>{'type': 'system', 'title': 'test_title', 'body': 'test_body', 'data': {'k': 'v', 'n': 1}, 'isRead': true, 'createdAt': Timestamp.fromMillisecondsSinceEpoch(1767225605000)};
      final model = AppNotification.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
      expect(model.id, 'doc-1');
    });
    test('Report (reports/{reportId})', () {
      final map = <String, dynamic>{'reporterId': 'test_reporterId', 'reportedUserId': 'test_reportedUserId', 'gameId': 'test_gameId', 'reason': 'other', 'description': 'test_description', 'status': 'dismissed', 'assignedTo': 'test_assignedTo', 'resolution': 'test_resolution', 'createdAt': Timestamp.fromMillisecondsSinceEpoch(1767225608000), 'updatedAt': Timestamp.fromMillisecondsSinceEpoch(1767225609000)};
      final model = Report.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
      expect(model.id, 'doc-1');
    });
    test('ModerationLog (moderation_logs/{logId})', () {
      final map = <String, dynamic>{'actorId': 'test_actorId', 'targetUserId': 'test_targetUserId', 'action': 'role_change', 'reason': 'test_reason', 'reportId': 'test_reportId', 'oldValue': 'test_oldValue', 'newValue': 'test_newValue', 'createdAt': Timestamp.fromMillisecondsSinceEpoch(1767225607000)};
      final model = ModerationLog.fromMap(map, 'doc-1');
      expect(model.toMap(), map);
      expect(model.id, 'doc-1');
    });
  });

  group('Eksik alanlarda varsayılanlar', () {
    test('AppUser boş dokümanda çökmez', () {
      final u = AppUser.fromMap(const {}, 'uid-1');
      expect(u.uid, 'uid-1');
      expect(u.role, SystemRole.player);
      expect(u.status, UserStatus.active);
      expect(u.settings.theme, 'dark');
    });
    test('Bilinmeyen enum değeri varsayılana düşer', () {
      expect(GamePhase.fromValue('bilinmeyen'), GamePhase.roleReveal);
      expect(Team.fromValue(null), Team.village);
    });
    test('Sunucu zamanı null ise FieldValue yazılır', () {
      final r = Room(id: 'r1', code: 'ABC123', narratorId: 'n', narratorName: 'N', status: RoomStatus.open);
      expect(r.toMap()['createdAt'], isA<FieldValue>());
    });
  });
}
