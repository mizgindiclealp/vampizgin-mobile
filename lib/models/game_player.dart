// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md
import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

/// 8 · games/{gameId}/players/{uid}
class GamePlayer {
  const GamePlayer({
    required this.uid,
    required this.displayName,
    required this.avatarId,
    this.isAlive = true,
    this.diedOnDay,
    this.deathCause,
    this.revealedRoleId,
    this.hasSeenRole = false,
    this.receivedVotesTotal = 0,
  });

  final String uid;
  final String displayName;
  final String avatarId;
  final bool isAlive;
  final int? diedOnDay;
  final DeathCause? deathCause;
  final String? revealedRoleId;
  final bool hasSeenRole;
  final int receivedVotesTotal;

  factory GamePlayer.fromMap(Map<String, dynamic> map, String id) => GamePlayer(
        uid: map['uid'] as String? ?? id,
        displayName: map['displayName'] as String? ?? '',
        avatarId: map['avatarId'] as String? ?? '',
        isAlive: map['isAlive'] as bool? ?? true,
        diedOnDay: (map['diedOnDay'] as num?)?.toInt(),
        deathCause: map['deathCause'] == null ? null : DeathCause.fromValue(map['deathCause'] as String?),
        revealedRoleId: map['revealedRoleId'] as String?,
        hasSeenRole: map['hasSeenRole'] as bool? ?? false,
        receivedVotesTotal: (map['receivedVotesTotal'] as num?)?.toInt() ?? 0,
      );

  factory GamePlayer.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      GamePlayer.fromMap(doc.data() ?? const {}, doc.id);

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'displayName': displayName,
        'avatarId': avatarId,
        'isAlive': isAlive,
        'diedOnDay': diedOnDay,
        'deathCause': deathCause?.value,
        'revealedRoleId': revealedRoleId,
        'hasSeenRole': hasSeenRole,
        'receivedVotesTotal': receivedVotesTotal,
      };

  GamePlayer copyWith({
    String? uid,
    String? displayName,
    String? avatarId,
    bool? isAlive,
    int? diedOnDay,
    DeathCause? deathCause,
    String? revealedRoleId,
    bool? hasSeenRole,
    int? receivedVotesTotal,
  }) =>
      GamePlayer(
        uid: uid ?? this.uid,
        displayName: displayName ?? this.displayName,
        avatarId: avatarId ?? this.avatarId,
        isAlive: isAlive ?? this.isAlive,
        diedOnDay: diedOnDay ?? this.diedOnDay,
        deathCause: deathCause ?? this.deathCause,
        revealedRoleId: revealedRoleId ?? this.revealedRoleId,
        hasSeenRole: hasSeenRole ?? this.hasSeenRole,
        receivedVotesTotal: receivedVotesTotal ?? this.receivedVotesTotal,
      );
}
