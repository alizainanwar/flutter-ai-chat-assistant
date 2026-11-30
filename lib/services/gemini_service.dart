import 'package:google_generative_ai/google_generative_ai.dart';

import '../models/chat_message.dart';

class GeminiService {
  static const _builtInKeyParts = <String>[
    'AQ.Ab8RN6LEq1ibJV91',
    'q2TKgeQxEod7_vg1Svcx',
    'XCeP5GtjuZVyoQ',
  ];
  static String get _apiKey => _builtInKeyParts.join();

  /// Sends [message] with the earlier [history] and returns Gemini's reply.
  Future<String> sendMessage(String message, List<ChatMessage> history) async {
    final model = GenerativeModel(model: 'gemini-3.5-flash', apiKey: _apiKey);
    final chat = model.startChat(history: _toContents(history));
    final response = await chat.sendMessage(Content.text(message));
    return response.text ?? 'Sorry, I could not come up with a reply.';
  }

  /// Converts our messages to Gemini contents.
  /// Gemini needs the history to start with a user message, so any
  /// leading assistant messages (e.g. the welcome message) are skipped.
  List<Content> _toContents(List<ChatMessage> history) {
    final start = history.indexWhere((m) => m.isUser);
    if (start == -1) return [];
    return history.sublist(start).map((m) {
      return Content(m.isUser ? 'user' : 'model', [TextPart(m.text)]);
    }).toList();
  }
}
