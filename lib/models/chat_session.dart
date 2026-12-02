import 'chat_message.dart';

/// One conversation in the sidebar: its own title and messages.
/// Each chat is saved separately, ChatGPT style.
class ChatSession {
  ChatSession({
    required this.id,
    required this.title,
    List<ChatMessage>? messages,
    DateTime? createdAt,
  })  : messages = messages ?? [],
        createdAt = createdAt ?? DateTime.now();

  final String id;
  String title;
  final List<ChatMessage> messages;
  final DateTime createdAt;

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'createdAt': createdAt.toIso8601String(),
        'messages': messages.map((m) => m.toMap()).toList(),
      };

  /// Same as [toMap] but with each message's attachments stripped
  /// (see [ChatMessage.toCloudMap]).
  Map<String, dynamic> toCloudMap() => {
        'id': id,
        'title': title,
        'createdAt': createdAt.toIso8601String(),
        'messages': messages.map((m) => m.toCloudMap()).toList(),
      };

  factory ChatSession.fromMap(Map<String, dynamic> map) => ChatSession(
        id: map['id'] as String,
        title: map['title'] as String,
        createdAt: DateTime.parse(map['createdAt'] as String),
        messages: (map['messages'] as List)
            .map(
              (e) => ChatMessage.fromMap(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList(),
      );
}
