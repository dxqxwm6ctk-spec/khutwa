import '../core/api_client.dart';
import '../models/chat_message.dart';

/// Wraps `/api/chat/*`. The backend keys a thread by "the other party's user
/// id" (therapistId when called by a patient, patientId when called by a
/// therapist) — [otherUserId] is always that other party, regardless of
/// which role is calling.
class ChatRepository {
  ChatRepository(this._api);

  final ApiClient _api;

  Future<List<ChatMessage>> getThread(String otherUserId, String currentUserId) async {
    final json = await _api.get('/chat/thread/$otherUserId') as Map<String, dynamic>;
    final messages = json['messages'] as List<dynamic>? ?? [];
    return messages.map((e) => ChatMessage.fromJson(e as Map<String, dynamic>, currentUserId)).toList();
  }

  Future<ChatMessage> sendMessage(String otherUserId, String text, String currentUserId) async {
    final json = await _api.post('/chat/thread/$otherUserId/messages', {'text': text}) as Map<String, dynamic>;
    return ChatMessage.fromJson(json, currentUserId);
  }

  /// Whether the other party has the app open. False when unknown.
  Future<bool> presence(String otherUserId) async {
    try {
      final json = await _api.get('/chat/presence/$otherUserId') as Map<String, dynamic>;
      return json['online'] == true;
    } catch (_) {
      return false;
    }
  }
}
