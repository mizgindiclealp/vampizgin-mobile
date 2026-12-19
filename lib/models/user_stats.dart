// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md
import 'package:cloud_firestore/cloud_firestore.dart';

/// 20 · user_stats/{uid}
class UserStats {
  const UserStats({
    required this.uid,
    required this.displayName,
    required this.avatarId,
    this.xp = 0,
    this.level = 1,
    this.title = 'Acemi Köylü',
    this.gamesPlayed = 0,
    this.wins = 0,
    this.losses = 0,
    this.winsByRole = const {},
    this.mvpCount = 0,
    this.seasonId,
    this.seasonXp = 0,
    this.seasonWins = 0,
    this.lastGameId,
    this.updatedAt,
  });

  final String uid;
  final String displayName;
  final String avatarId;
  final int xp;
  final int level;
  final String title;
  final int gamesPlayed;
  final int wins;
  final int losses;
  final Map<String, int> winsByRole;
  final int mvpCount;
  final String? seasonId;
  final int seasonXp;
  final int seasonWins;
  final String? lastGameId;
  final DateTime? updatedAt;

  factory UserStats.fromMap(Map<String, dynamic> map, String id) => UserStats(
        uid: map['uid'] as String? ?? id,
        displayName: map['displayName'] as String? ?? '',
        avatarId: map['avatarId'] as String? ?? '',
        xp: (map['xp'] as num?)?.toInt() ?? 0,
        level: (map['level'] as num?)?.toInt() ?? 1,
        title: map['title'] as String? ?? 'Acemi Köylü',
        gamesPlayed: (map['gamesPlayed'] as num?)?.toInt() ?? 0,
        wins: (map['wins'] as num?)?.toInt() ?? 0,
        losses: (map['losses'] as num?)?.toInt() ?? 0,
        winsByRole: (map['winsByRole'] as Map? ?? const {}).map((key, v) => MapEntry(key as String, (v as num).toInt())),
        mvpCount: (map['mvpCount'] as num?)?.toInt() ?? 0,
        seasonId: map['seasonId'] as String?,
        seasonXp: (map['seasonXp'] as num?)?.toInt() ?? 0,
        seasonWins: (map['seasonWins'] as num?)?.toInt() ?? 0,
        lastGameId: map['lastGameId'] as String?,
        updatedAt: _date(map['updatedAt']),
      );

  factory UserStats.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      UserStats.fromMap(doc.data() ?? const {}, doc.id);

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'displayName': displayName,
        'avatarId': avatarId,
        'xp': xp,
        'level': level,
        'title': title,
        'gamesPlayed': gamesPlayed,
        'wins': wins,
        'losses': losses,
        'winsByRole': winsByRole,
        'mvpCount': mvpCount,
        'seasonId': seasonId,
        'seasonXp': seasonXp,
        'seasonWins': seasonWins,
        'lastGameId': lastGameId,
        'updatedAt': updatedAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(updatedAt!),
      };

  UserStats copyWith({
    String? uid,
    String? displayName,
    String? avatarId,
    int? xp,
    int? level,
    String? title,
    int? gamesPlayed,
    int? wins,
    int? losses,
    Map<String, int>? winsByRole,
    int? mvpCount,
    String? seasonId,
    int? seasonXp,
    int? seasonWins,
    String? lastGameId,
    DateTime? updatedAt,
  }) =>
      UserStats(
        uid: uid ?? this.uid,
        displayName: displayName ?? this.displayName,
        avatarId: avatarId ?? this.avatarId,
        xp: xp ?? this.xp,
        level: level ?? this.level,
        title: title ?? this.title,
        gamesPlayed: gamesPlayed ?? this.gamesPlayed,
        wins: wins ?? this.wins,
        losses: losses ?? this.losses,
        winsByRole: winsByRole ?? this.winsByRole,
        mvpCount: mvpCount ?? this.mvpCount,
        seasonId: seasonId ?? this.seasonId,
        seasonXp: seasonXp ?? this.seasonXp,
        seasonWins: seasonWins ?? this.seasonWins,
        lastGameId: lastGameId ?? this.lastGameId,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  static DateTime? _date(Object? v) =>
      v is Timestamp ? v.toDate() : (v is DateTime ? v : null);
}
