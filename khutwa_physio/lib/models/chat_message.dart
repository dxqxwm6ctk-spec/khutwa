import 'bi.dart';

class ChatMessage {
  const ChatMessage({
    required this.key,
    required this.fromPatient,
    required this.time,
    required this.text,
  });

  final String key;
  final bool fromPatient;
  final Bi time;
  final Bi text;

  /// From `GET /api/chat/thread/:otherUserId` (a `messages[]` entry) or
  /// `POST /api/chat/thread/:otherUserId/messages`:
  /// `{ id, senderId, text, createdAt, sender: { id, name } }`.
  /// [currentUserId] decides [fromPatient] — really "sent by me", the field
  /// name is kept as-is since screens already read it that way.
  factory ChatMessage.fromJson(Map<String, dynamic> json, String currentUserId) {
    final createdAt = DateTime.tryParse(json['createdAt'] as String? ?? '');
    final time = createdAt == null
        ? ''
        : '${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}';
    return ChatMessage(
      key: json['id'] as String? ?? '',
      fromPatient: (json['senderId'] as String?) == currentUserId,
      time: Bi(time, time),
      text: Bi(json['text'] as String? ?? '', json['text'] as String? ?? ''),
    );
  }
}

/// The person on the other side of a chat thread.
class ChatPartner {
  const ChatPartner({required this.id, required this.name, required this.initials});

  /// Their user id (the thread key on the API).
  final String id;
  final Bi name;
  final Bi initials;
}
