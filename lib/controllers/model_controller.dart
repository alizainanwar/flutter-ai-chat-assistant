import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Which AI model the app talks to. The customer can switch it from
/// the sidebar — if one model stops answering, another one is one tap
/// away. Most options are Gemini models; the Llama one runs on Groq.
class ModelController extends GetxController {
  static const defaultModel = 'gemini-3.5-flash-lite';

  /// The Groq model (openai/gpt-oss-120b). llama-3.3-70b-versatile
  /// was shut down by Groq on 16 Aug 2026 — Groq's own deprecation
  /// page recommends gpt-oss-120b as its replacement. Verified live
  /// 8 Dec 2026.
  static const groqModel = 'openai/gpt-oss-120b';

  /// The fast Groq model (openai/gpt-oss-20b). The owner asked for
  /// llama-3.1-8b-instant, but a live call on 8 Dec 2026 returned
  /// 404 model_not_found — Groq shut it down on 16 Aug 2026 and
  /// recommends gpt-oss-20b as its replacement. Verified live
  /// 8 Dec 2026.
  static const groqModelFast = 'openai/gpt-oss-20b';

  /// True when [id] is a Groq model (chat goes through GroqService).
  static bool isGroqModel(String id) =>
      id == groqModel || id == groqModelFast;

  /// The other Groq model — the first fallback when the selected
  /// Groq model is limited.
  static String otherGroqModel(String id) =>
      id == groqModelFast ? groqModel : groqModelFast;

  /// Model id -> short label shown in the picker.
  static const models = {
    'gemini-3.5-flash-lite': 'Flash Lite',
    'gemini-3-flash-preview': 'Flash Preview',
    'gemini-3.5-flash': 'Flash',
    'openai/gpt-oss-120b': 'Groq GPT-OSS 120B',
    'openai/gpt-oss-20b': 'Groq GPT-OSS 20B',
  };

  final _box = GetStorage();
  final selectedModel = defaultModel.obs;

  @override
  void onInit() {
    super.onInit();
    final saved = _box.read<String>('gemini_model');
    if (saved != null && models.containsKey(saved)) {
      selectedModel.value = saved;
    }
  }

  void selectModel(String id) {
    selectedModel.value = id;
    _box.write('gemini_model', id);
  }
}
