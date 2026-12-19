// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md
import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

/// 13 · games/{gameId}/messages/{messageId}
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.channel,
    required this.senderId,
    required this.senderName,
    required this.text,
    this.createdAt,
  });

  /// Firestore doküman kimliği (dokümanın içinde saklanmaz).
  final String id;
  final ChatChannel channel;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime? createdAt;

  factory ChatMessage.fromMap(Map<String, dynamic> map, String id) => ChatMessage(
        id: id,
        channel: ChatChannel.fromValue(map['channel'] as String?),
        senderId: map['senderId'] as String? ?? '',
        senderName: map['senderName'] as String? ?? '',
        text: map['text'] as String? ?? '',
        createdAt: _date(map['createdAt']),
      );

  factory ChatMessage.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      ChatMessage.fromMap(doc.data() ?? const {}, doc.id);

  Map<String, dynamic> toMap() => {
        'channel': channel.value,
        'senderId': senderId,
        'senderName': senderName,
        'text': text,
        'createdAt': createdAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(createdAt!),
      };

  ChatMessage copyWith({
    ChatChannel? channel,
    String? senderId,
    String? senderName,
    String? text,
    DateTime? createdAt,
  }) =>
      ChatMessage(
        id: id,
        channel: channel ?? this.channel,
        senderId: senderId ?? this.senderId,
        senderName: senderName ?? this.senderName,
        text: text ?? this.text,
        createdAt: createdAt ?? this.createdAt,
      );

  static DateTime? _date(Object? v) =>
      v is Timestamp ? v.toDate() : (v is DateTime ? v : null);
}
