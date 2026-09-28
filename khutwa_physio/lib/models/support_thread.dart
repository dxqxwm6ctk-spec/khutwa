import '../core/format.dart';

/// One message in a support conversation with the admin team.
class SupportMessage {
  const SupportMessage({required this.id, required this.fromAdmin, required this.text, required this.time});

  final String id;
  final bool fromAdmin;
  final String text;
  final String time;

  /// From `GET /api/support/thread` or `POST .../messages`:
  /// `{ id, senderId, fromAdmin, text, createdAt, readAt, sender }`.
  factory SupportMessage.fromJson(Map<String, dynamic> json) {
    final createdAt = DateTime.tryParse(json['createdAt'] as String? ?? '')?.toLocal();
    return SupportMessage(
      id: json['id'] as String? ?? '',
      fromAdmin: json['fromAdmin'] as bool? ?? false,
      text: json['text'] as String? ?? '',
      time: createdAt == null ? '' : clockTime(createdAt, true),
    );
  }
}

enum SupportThreadStatus { pending, active, closed }

SupportThreadStatus _statusOf(String? raw) => switch (raw) {
      'ACTIVE' => SupportThreadStatus.active,
      'CLOSED' => SupportThreadStatus.closed,
      _ => SupportThreadStatus.pending,
    };

/// A support conversation between the current user and the admin team.
class SupportThread {
  const SupportThread({required this.id, required this.status, required this.messages});

  final String id;
  final SupportThreadStatus status;
  final List<SupportMessage> messages;

  /// From `GET /api/support/thread`, `POST /api/support/thread`, or a
  /// `support:*` realtime/refresh payload: `{ id, status, messages[] }`.
  factory SupportThread.fromJson(Map<String, dynamic> json) => SupportThread(
        id: json['id'] as String? ?? '',
        status: _statusOf(json['status'] as String?),
        messages: (json['messages'] as List? ?? [])
            .map((m) => SupportMessage.fromJson(Map<String, dynamic>.from(m as Map)))
            .toList(),
      );
}
