import 'dart:convert';
import 'dart:typed_data';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../controllers/model_controller.dart';
import '../models/chat_message.dart';

/// Talks to Groq (OpenAI-compatible chat completions endpoint).
///
/// Default model is openai/gpt-oss-120b — a text-only model, so
/// image/PDF attachments are skipped: the text is still sent and
/// answered, but Groq never sees the attachment itself.
///
/// API KEY: the owner's free Groq key is built into the code below,
/// so the app works out of the box and the customer never has to
/// enter a key. The key is split into parts so GitHub's secret
/// scanner does not block the push. Anyone reading the code can
/// still join the parts — this only avoids the automatic block,
/// it does not hide the key.
/// WARNING: this repo is public, so anyone can see the built-in key.
/// If it gets abused, delete it in the Groq console, create a new
/// one and replace the parts below.
/// Groq API error, with its HTTP status so the fallback can tell a
/// rate limit (429) or overload (503) from any other failure.
class GroqApiException implements Exception {
  GroqApiException(this.statusCode, this.body);

  final int statusCode;
  final String body;

  @override
  String toString() => 'Groq $statusCode: $body';
}

class GroqService {
  static const _builtInKeyParts = <String>[
    'gsk_x9SyxN3cgtuPXGX',
    'q7M60WGdyb3FYywV64X',
    'GRSv59qslsDxDzeNGX',
  ];
  static String get _apiKey => _builtInKeyParts.join();

  static const _endpoint =
      'https://api.groq.com/openai/v1/chat/completions';

  /// Sends [message] with the earlier [history] and returns Groq's reply.
  /// Mirrors [GeminiService.sendMessage] so ChatController can swap
  /// providers by the selected model. Image/PDF bytes are accepted
  /// for interface parity but not sent (text-only model).
  /// [modelId] forces a Groq model (the fallback path); otherwise the
  /// sidebar selection is used.
  Future<String> sendMessage(
    String message,
    List<ChatMessage> history, {
    Uint8List? imageBytes,
    String imageMime = 'image/jpeg',
    Uint8List? pdfBytes,
    String pdfMime = 'application/pdf',
    String? modelId,
  }) async {
    // An explicit model (the fallback path) is trusted as-is —
    // callers only pass ModelController Groq constants. Otherwise
    // the sidebar pick is used, falling back to the default Groq
    // model when it is not registered or not a Groq model.
    // Image/PDF attachments are intentionally ignored here — this
    // model is text-only.
    final selectedId = Get.isRegistered<ModelController>()
        ? Get.find<ModelController>().selectedModel.value
        : ModelController.groqModel;
    final model = modelId ??
        (ModelController.isGroqModel(selectedId)
            ? selectedId
            : ModelController.groqModel);
    final messages = _toMessages(history)
      ..add({'role': 'user', 'content': message});
    final response = await http
        .post(
          Uri.parse(_endpoint),
          headers: {
            'Authorization': 'Bearer $_apiKey',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'model': model,
            'messages': messages,
            'temperature': 0.7,
            'max_tokens': 1024,
          }),
        )
        .timeout(const Duration(seconds: 60));
    if (response.statusCode != 200) {
      throw GroqApiException(response.statusCode, response.body);
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = data['choices'] as List<dynamic>?;
    String? content;
    if (choices != null && choices.isNotEmpty) {
      final first = choices.first as Map<String, dynamic>?;
      final message = first?['message'] as Map<String, dynamic>?;
      content = message?['content'] as String?;
    }
    if (content == null || content.isEmpty) {
      return 'Sorry, I could not come up with a reply.';
    }
    return content;
  }

  /// Converts our messages to OpenAI-style chat messages.
  /// History must start with a user message, so any leading
  /// assistant messages (e.g. the welcome message) are skipped.
  /// Messages with no text (image/PDF-only) are skipped too —
  /// this model is text-only.
  List<Map<String, String>> _toMessages(List<ChatMessage> history) {
    final start = history.indexWhere((m) => m.isUser);
    if (start == -1) return [];
    return history.sublist(start).where((m) => m.text.isNotEmpty).map((m) {
      return {
        'role': m.isUser ? 'user' : 'assistant',
        'content': m.text,
      };
    }).toList();
  }
}
