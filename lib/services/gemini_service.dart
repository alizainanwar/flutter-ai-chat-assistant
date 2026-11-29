import 'package:get_storage/get_storage.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/chat_message.dart';


/// Talks to Google Gemini (model gemini-3.5-flash) using an API key stored
/// locally via [GetStorage].
class GeminiService {
  static const _storageKey = 'gemini_api_key';
  static const _modelName = 'gemini-3.5-flash';

  final GetStorage _box = GetStorage();

  /// Returns the saved Gemini API key, or `null` if none is stored yet.
  String? get apiKey {
    final key = _box.read<String>(_storageKey)?.trim();
    if (key == null || key.isEmpty) return null;
    return key;
  }

  /// Whether a non-empty Gemini API key is saved locally.
  bool get hasApiKey => apiKey != null;

  /// Persists [key] locally on the device.
  void saveApiKey(String key) {
    _box.write(_storageKey, key.trim());
  }

  /// Sends [message] with the earlier [history] and returns Gemini's reply.
  Future<String> sendMessage(String message, List<ChatMessage> history) async {
    final key = apiKey;
    if (key == null || key.isEmpty) {
      throw Exception('Gemini API key not set yet.');
    }

    final model = GenerativeModel(model: _modelName, apiKey: key);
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
