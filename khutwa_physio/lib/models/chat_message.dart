import '../core/format.dart';
import 'bi.dart';

/// A photo or PDF sent in chat. The bytes are fetched through a signed link.
class ChatFile {
  const ChatFile({required this.id, required this.name, required this.mimeType, required this.sizeBytes});

  final String id;
  final String name;
  final String mimeType;
  final int sizeBytes;

  bool get isImage => mimeType.startsWith('image/');

  factory ChatFile.fromJson(Map<String, dynamic> json) => ChatFile(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        mimeType: json['mimeType'] as String? ?? '',
        sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      );
}

class ChatMessage {
  const ChatMessage({
    required this.key,
    required this.fromPatient,
    required this.time,
    required this.text,
    this.readAt,
    this.file,
  });

  final String key;
  final bool fromPatient;
  final Bi time;
  final Bi text;

  /// When the other party saw it (only meaningful for my own messages).
  final DateTime? readAt;
  final ChatFile? file;

  ChatMessage copyWith({DateTime? readAt}) =>
      ChatMessage(key: key, fromPatient: fromPatient, time: time, text: text, readAt: readAt ?? this.readAt, file: file);

  /// From `GET /api/chat/thread/:otherUserId` (a `messages[]` entry) or
  /// `POST /api/chat/thread/:otherUserId/messages|files`:
  /// `{ id, senderId, text, createdAt, readAt, attachment?, sender }`.
  /// [currentUserId] decides [fromPatient] — really "sent by me", the field
  /// name is kept as-is since screens already read it that way.
  factory ChatMessage.fromJson(Map<String, dynamic> json, String currentUserId) {
    final createdAt = DateTime.tryParse(json['createdAt'] as String? ?? '')?.toLocal();
    final attachment = json['attachment'];
    return ChatMessage(
      key: json['id'] as String? ?? '',
      fromPatient: (json['senderId'] as String?) == currentUserId,
      time: createdAt == null ? const Bi('', '') : Bi(clockTime(createdAt, true), clockTime(createdAt, false)),
      text: Bi(json['text'] as String? ?? '', json['text'] as String? ?? ''),
      readAt: DateTime.tryParse(json['readAt'] as String? ?? '')?.toLocal(),
      file: attachment is Map ? ChatFile.fromJson(Map<String, dynamic>.from(attachment)) : null,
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
