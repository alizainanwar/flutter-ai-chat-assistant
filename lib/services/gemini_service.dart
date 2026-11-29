import 'package:get_storage/get_storage.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

import '../models/chat_message.dart';

/// Talks to Google Gemini (model gemini-3.5-flash).
///
/// Note: gemini-1.5-flash is retired and gemini-2.5-flash is no longer
/// available to new users, so the app uses gemini-3.5-flash.
///
/// API KEY: the user pastes their free key from Google AI Studio
/// (https://aistudio.google.com) inside the app (key icon, top right).
/// It is saved on the device only (GetStorage) — never in code, and
/// never committed to GitHub.
class GeminiService {
  static const _keyName = 'gemini_api_key';
  final _box = GetStorage();

  bool get hasApiKey => (apiKey ?? '').isNotEmpty;

  String? get apiKey => _box.read<String>(_keyName);

  void saveApiKey(String key) => _box.write(_keyName, key.trim());

  /// Sends [message] with the earlier [history] and returns Gemini's reply.
  Future<String> sendMessage(String message, List<ChatMessage> history) async {
    final key = apiKey;
    if (key == null || key.isEmpty) {
      throw Exception('Gemini API key not set yet.');
    }

    final model = GenerativeModel(model: 'gemini-3.5-flash', apiKey: key);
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
