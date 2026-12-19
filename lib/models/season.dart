// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md
import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

/// 21 · seasons/{seasonId}
class Season {
  const Season({
    required this.id,
    required this.name,
    required this.startsAt,
    required this.endsAt,
    required this.status,
    this.topPlayers = const [],
  });

  /// Firestore doküman kimliği (dokümanın içinde saklanmaz).
  final String id;
  final String name;
  final DateTime startsAt;
  final DateTime endsAt;
  final SeasonStatus status;
  final List<Map<String, dynamic>> topPlayers;

  factory Season.fromMap(Map<String, dynamic> map, String id) => Season(
        id: id,
        name: map['name'] as String? ?? '',
        startsAt: _date(map['startsAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
        endsAt: _date(map['endsAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
        status: SeasonStatus.fromValue(map['status'] as String?),
        topPlayers: (map['topPlayers'] as List? ?? const []).map((e) => Map<String, dynamic>.from(e as Map)).toList(),
      );

  factory Season.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Season.fromMap(doc.data() ?? const {}, doc.id);

  Map<String, dynamic> toMap() => {
        'name': name,
        'startsAt': Timestamp.fromDate(startsAt),
        'endsAt': Timestamp.fromDate(endsAt),
        'status': status.value,
        'topPlayers': topPlayers,
      };

  Season copyWith({
    String? name,
    DateTime? startsAt,
    DateTime? endsAt,
    SeasonStatus? status,
    List<Map<String, dynamic>>? topPlayers,
  }) =>
      Season(
        id: id,
        name: name ?? this.name,
        startsAt: startsAt ?? this.startsAt,
        endsAt: endsAt ?? this.endsAt,
        status: status ?? this.status,
        topPlayers: topPlayers ?? this.topPlayers,
      );

  static DateTime? _date(Object? v) =>
      v is Timestamp ? v.toDate() : (v is DateTime ? v : null);
}
