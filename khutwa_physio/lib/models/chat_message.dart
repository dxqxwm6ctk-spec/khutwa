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
}
