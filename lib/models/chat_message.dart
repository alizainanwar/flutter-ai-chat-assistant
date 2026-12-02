import 'dart:convert';
import 'dart:typed_data';

/// One chat message: either from the user or from the AI assistant.
/// A user message can carry an uploaded image (stored as base64 so it
/// survives in GetStorage with the rest of the chat history), or an
/// uploaded PDF ([pdfBase64] + [pdfName]) that Gemini reads and answers
/// about. A message can also be a reply: [replyToText] is the quoted
/// message it answers, [replyToIsUser] says who wrote that message.
class ChatMessage {
  ChatMessage({
    required this.text,
    required this.isUser,
    DateTime? time,
    this.imageBase64,
    this.imageMime = 'image/jpeg',
    this.pdfBase64,
    this.pdfName,
    this.replyToText,
    this.replyToIsUser = false,
  }) : time = time ?? DateTime.now();

  final String text;
  final bool isUser;
  final DateTime time;
  final String? imageBase64;
  final String imageMime;
  final String? pdfBase64;
  final String? pdfName;
  final String? replyToText;
  final bool replyToIsUser;

  bool get hasImage => imageBase64 != null && imageBase64!.isNotEmpty;

  bool get hasPdf => pdfBase64 != null && pdfBase64!.isNotEmpty;

  bool get isReply => replyToText != null && replyToText!.isNotEmpty;

  Uint8List? get imageBytes =>
      hasImage ? base64Decode(imageBase64!) : null;

  Uint8List? get pdfBytes => hasPdf ? base64Decode(pdfBase64!) : null;

  Map<String, dynamic> toMap() => {
        'text': text,
        'isUser': isUser,
        'time': time.toIso8601String(),
        'imageBase64': imageBase64,
        'imageMime': imageMime,
        'pdfBase64': pdfBase64,
        'pdfName': pdfName,
        'replyToText': replyToText,
        'replyToIsUser': replyToIsUser,
      };

  /// Same as [toMap] but without the image/PDF data — a Firestore
  /// document caps at 1 MB, so attachments stay on the device only.
  Map<String, dynamic> toCloudMap() => toMap()
    ..['imageBase64'] = null
    ..['pdfBase64'] = null;

  factory ChatMessage.fromMap(Map<String, dynamic> map) => ChatMessage(
        text: map['text'] as String,
        isUser: map['isUser'] as bool,
        time: DateTime.parse(map['time'] as String),
        imageBase64: map['imageBase64'] as String?,
        imageMime: map['imageMime'] as String? ?? 'image/jpeg',
        pdfBase64: map['pdfBase64'] as String?,
        pdfName: map['pdfName'] as String?,
        replyToText: map['replyToText'] as String?,
        replyToIsUser: map['replyToIsUser'] as bool? ?? false,
      );
}
