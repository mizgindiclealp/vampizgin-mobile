// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md
import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';
import 'room_settings.dart';

/// 7 · games/{gameId}
class Game {
  const Game({
    required this.id,
    required this.roomId,
    required this.narratorId,
    required this.status,
    required this.phase,
    this.dayNumber = 1,
    this.phaseEndsAt,
    this.settings = const RoomSettings(),
    this.playerIds = const [],
    this.aliveIds = const [],
    this.roleCounts = const {},
    this.winnerTeam,
    this.mvpIds = const [],
    this.rewardsDistributed = false,
    this.seasonId,
    this.startedAt,
    this.finishedAt,
  });

  /// Firestore doküman kimliği (dokümanın içinde saklanmaz).
  final String id;
  final String roomId;
  final String narratorId;
  final GameStatus status;
  final GamePhase phase;
  final int dayNumber;
  final DateTime? phaseEndsAt;
  final RoomSettings settings;
  final List<String> playerIds;
  final List<String> aliveIds;
  final Map<String, int> roleCounts;
  final WinnerTeam? winnerTeam;
  final List<String> mvpIds;
  final bool rewardsDistributed;
  final String? seasonId;
  final DateTime? startedAt;
  final DateTime? finishedAt;

  factory Game.fromMap(Map<String, dynamic> map, String id) => Game(
        id: id,
        roomId: map['roomId'] as String? ?? '',
        narratorId: map['narratorId'] as String? ?? '',
        status: GameStatus.fromValue(map['status'] as String?),
        phase: GamePhase.fromValue(map['phase'] as String?),
        dayNumber: (map['dayNumber'] as num?)?.toInt() ?? 1,
        phaseEndsAt: _date(map['phaseEndsAt']),
        settings: RoomSettings.fromMap(Map<String, dynamic>.from(map['settings'] as Map? ?? const {})),
        playerIds: List<String>.from(map['playerIds'] as List? ?? const []),
        aliveIds: List<String>.from(map['aliveIds'] as List? ?? const []),
        roleCounts: (map['roleCounts'] as Map? ?? const {}).map((key, v) => MapEntry(key as String, (v as num).toInt())),
        winnerTeam: map['winnerTeam'] == null ? null : WinnerTeam.fromValue(map['winnerTeam'] as String?),
        mvpIds: List<String>.from(map['mvpIds'] as List? ?? const []),
        rewardsDistributed: map['rewardsDistributed'] as bool? ?? false,
        seasonId: map['seasonId'] as String?,
        startedAt: _date(map['startedAt']),
        finishedAt: _date(map['finishedAt']),
      );

  factory Game.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Game.fromMap(doc.data() ?? const {}, doc.id);

  Map<String, dynamic> toMap() => {
        'roomId': roomId,
        'narratorId': narratorId,
        'status': status.value,
        'phase': phase.value,
        'dayNumber': dayNumber,
        'phaseEndsAt': phaseEndsAt == null ? null : Timestamp.fromDate(phaseEndsAt!),
        'settings': settings.toMap(),
        'playerIds': playerIds,
        'aliveIds': aliveIds,
        'roleCounts': roleCounts,
        'winnerTeam': winnerTeam?.value,
        'mvpIds': mvpIds,
        'rewardsDistributed': rewardsDistributed,
        'seasonId': seasonId,
        'startedAt': startedAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(startedAt!),
        'finishedAt': finishedAt == null ? null : Timestamp.fromDate(finishedAt!),
      };

  Game copyWith({
    String? roomId,
    String? narratorId,
    GameStatus? status,
    GamePhase? phase,
    int? dayNumber,
    DateTime? phaseEndsAt,
    RoomSettings? settings,
    List<String>? playerIds,
    List<String>? aliveIds,
    Map<String, int>? roleCounts,
    WinnerTeam? winnerTeam,
    List<String>? mvpIds,
    bool? rewardsDistributed,
    String? seasonId,
    DateTime? startedAt,
    DateTime? finishedAt,
  }) =>
      Game(
        id: id,
        roomId: roomId ?? this.roomId,
        narratorId: narratorId ?? this.narratorId,
        status: status ?? this.status,
        phase: phase ?? this.phase,
        dayNumber: dayNumber ?? this.dayNumber,
        phaseEndsAt: phaseEndsAt ?? this.phaseEndsAt,
        settings: settings ?? this.settings,
        playerIds: playerIds ?? this.playerIds,
        aliveIds: aliveIds ?? this.aliveIds,
        roleCounts: roleCounts ?? this.roleCounts,
        winnerTeam: winnerTeam ?? this.winnerTeam,
        mvpIds: mvpIds ?? this.mvpIds,
        rewardsDistributed: rewardsDistributed ?? this.rewardsDistributed,
        seasonId: seasonId ?? this.seasonId,
        startedAt: startedAt ?? this.startedAt,
        finishedAt: finishedAt ?? this.finishedAt,
      );

  static DateTime? _date(Object? v) =>
      v is Timestamp ? v.toDate() : (v is DateTime ? v : null);
}
