import 'dart:convert';
import 'dart:typed_data';

/// One chat message: either from the user or from the AI assistant.
/// A user message can carry an uploaded image (stored as base64 so it
/// survives in GetStorage with the rest of the chat history).
/// A message can also be a reply: [replyToText] is the quoted message
/// it answers, [replyToIsUser] says who wrote that message.
class ChatMessage {
  ChatMessage({
    required this.text,
    required this.isUser,
    DateTime? time,
    this.imageBase64,
    this.imageMime = 'image/jpeg',
    this.replyToText,
    this.replyToIsUser = false,
  }) : time = time ?? DateTime.now();

  final String text;
  final bool isUser;
  final DateTime time;
  final String? imageBase64;
  final String imageMime;
  final String? replyToText;
  final bool replyToIsUser;

  bool get hasImage => imageBase64 != null && imageBase64!.isNotEmpty;

  bool get isReply => replyToText != null && replyToText!.isNotEmpty;

  Uint8List? get imageBytes =>
      hasImage ? base64Decode(imageBase64!) : null;

  Map<String, dynamic> toMap() => {
        'text': text,
        'isUser': isUser,
        'time': time.toIso8601String(),
        'imageBase64': imageBase64,
        'imageMime': imageMime,
        'replyToText': replyToText,
        'replyToIsUser': replyToIsUser,
      };

  factory ChatMessage.fromMap(Map<String, dynamic> map) => ChatMessage(
        text: map['text'] as String,
        isUser: map['isUser'] as bool,
        time: DateTime.parse(map['time'] as String),
        imageBase64: map['imageBase64'] as String?,
        imageMime: map['imageMime'] as String? ?? 'image/jpeg',
        replyToText: map['replyToText'] as String?,
        replyToIsUser: map['replyToIsUser'] as bool? ?? false,
      );
}
