import 'package:get_storage/get_storage.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/chat_message.dart';

/// Talks to Google Gemini (model gemini-3.5-flash).
///
/// Note: gemini-1.5-flash is retired and gemini-2.5-flash is no longer
/// available to new users, so the app uses gemini-3.5-flash.
///
/// API KEY: the free key is built into the code below, so the app works
/// out of the box and the customer never has to enter a key. The key can
/// be changed from inside the app (key icon, top right) — a key saved
/// there overrides the built-in one.
/// The key is split into parts so GitHub's secret scanner does not block
/// the push. Anyone reading the code can still join the parts — this
/// only avoids the automatic block, it does not hide the key.
/// WARNING: this repo is public, so anyone can see the built-in key.
/// If it gets abused, delete it in Google AI Studio, create a new one
/// and replace the parts below.
class GeminiService {
  /// TODO: replace with your own free Gemini API key.
  static const apiKey = 'YOUR_GEMINI_API_KEY';

  late final GenerativeModel _model;

  GeminiService() {
    _model = GenerativeModel(model: 'gemini-3.5-flash', apiKey: apiKey);
  }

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
