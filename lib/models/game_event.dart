// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md
import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

/// 12 · games/{gameId}/events/{eventId}
class GameEvent {
  const GameEvent({
    required this.id,
    required this.dayNumber,
    required this.phase,
    required this.type,
    required this.text,
    this.data = const {},
    this.createdAt,
  });

  /// Firestore doküman kimliği (dokümanın içinde saklanmaz).
  final String id;
  final int dayNumber;
  final GamePhase phase;
  final GameEventType type;
  final String text;
  final Map<String, dynamic> data;
  final DateTime? createdAt;

  factory GameEvent.fromMap(Map<String, dynamic> map, String id) => GameEvent(
        id: id,
        dayNumber: (map['dayNumber'] as num?)?.toInt() ?? 0,
        phase: GamePhase.fromValue(map['phase'] as String?),
        type: GameEventType.fromValue(map['type'] as String?),
        text: map['text'] as String? ?? '',
        data: Map<String, dynamic>.from(map['data'] as Map? ?? const {}),
        createdAt: _date(map['createdAt']),
      );

  factory GameEvent.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      GameEvent.fromMap(doc.data() ?? const {}, doc.id);

  Map<String, dynamic> toMap() => {
        'dayNumber': dayNumber,
        'phase': phase.value,
        'type': type.value,
        'text': text,
        'data': data,
        'createdAt': createdAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(createdAt!),
      };

  GameEvent copyWith({
    int? dayNumber,
    GamePhase? phase,
    GameEventType? type,
    String? text,
    Map<String, dynamic>? data,
    DateTime? createdAt,
  }) =>
      GameEvent(
        id: id,
        dayNumber: dayNumber ?? this.dayNumber,
        phase: phase ?? this.phase,
        type: type ?? this.type,
        text: text ?? this.text,
        data: data ?? this.data,
        createdAt: createdAt ?? this.createdAt,
      );

  static DateTime? _date(Object? v) =>
      v is Timestamp ? v.toDate() : (v is DateTime ? v : null);
}
