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

  /// One corrupt message is skipped, the rest of the chat is kept.
  /// A corrupt id/title/date still drops the whole chat — the
  /// controller skips that chat and keeps the others.
  factory ChatSession.fromMap(Map<String, dynamic> map) {
    final messages = <ChatMessage>[];
    final raw = map['messages'];
    if (raw is List) {
      for (final e in raw) {
        try {
          messages.add(
            ChatMessage.fromMap(
              Map<String, dynamic>.from(e as Map),
            ),
          );
        } catch (_) {
          // Skip one corrupt message, keep the rest of the chat.
        }
      }
    }
    return ChatSession(
      id: map['id'] as String,
      title: map['title']?.toString() ?? 'New chat',
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      messages: messages,
    );
  }
}
