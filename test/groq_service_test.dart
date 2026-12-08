import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_ai_chat_assistant/controllers/auth_controller.dart';
import 'package:flutter_ai_chat_assistant/controllers/chat_controller.dart';
import 'package:flutter_ai_chat_assistant/controllers/model_controller.dart';
import 'package:flutter_ai_chat_assistant/controllers/theme_controller.dart';
import 'package:flutter_ai_chat_assistant/services/gemini_service.dart';
import 'package:flutter_ai_chat_assistant/services/groq_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Groq as a second AI provider, alongside Gemini.
/// The live tests below call the real Groq API with the built-in key
/// (never printed) and assert a non-empty reply — they need network,
/// like the app itself. The other tests are offline-safe.
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // The test binding installs a mock HttpClient that answers 400 to
    // every request — clear it so the live API tests below reach the
    // real network (the app itself needs network too).
    HttpOverrides.global = null;
    final dir = await Directory.systemTemp.createTemp('groq_service_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (MethodCall call) async {
            if (call.method == 'getApplicationDocumentsDirectory') {
              return dir.path;
            }
            return null;
          },
        );
    await GetStorage.init();
  });

  setUp(() async {
    await GetStorage().erase();
    Get.reset();
  });

  tearDown(Get.reset);

  test(
    'Groq answers a short prompt (live API call)',
    () async {
      // No ModelController registered: the service falls back to its
      // default Groq model, which is what this test verifies.
      final reply = await GroqService().sendMessage(
        'Reply with just the word OK and nothing else.',
        [],
      );
      expect(reply.trim(), isNotEmpty);
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );

  test(
    'Groq fast model answers a short prompt (live API call)',
    () async {
      final reply = await GroqService().sendMessage(
        'Reply with just the word OK and nothing else.',
        [],
        modelId: ModelController.groqModelFast,
      );
      expect(reply.trim(), isNotEmpty);
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );

  test(
    'ChatController routes to Groq when the Groq model is selected',
    () async {
      Get.put(GeminiService());
      Get.put(GroqService());
      final mc = Get.put(ModelController());
      Get.put(ThemeController());
      Get.put(AuthController());
      final chat = Get.put(ChatController());
      mc.selectModel(ModelController.groqModel);

      chat.inputController.text =
          'Reply with just the word OK and nothing else.';
      chat.sendMessage();
      // Welcome + user message are already there; wait for the AI
      // reply to arrive through the live Groq call.
      final deadline = DateTime.now().add(const Duration(minutes: 2));
      while (chat.messages.length < 3 &&
          DateTime.now().isBefore(deadline)) {
        await Future.delayed(const Duration(seconds: 2));
      }
      expect(chat.messages.length, greaterThanOrEqualTo(3));
      final reply = chat.messages.last;
      expect(reply.isUser, isFalse);
      expect(reply.text.trim(), isNotEmpty);
      // A real reply from Groq — not the "could not reach" error
      // message the controller adds when the call fails, and not the
      // fallback note either: the primary provider answered.
      expect(reply.text.contains('could not reach'), isFalse);
      expect(reply.text.contains('Switched to the backup model'), isFalse);
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );

  test('ModelController lists both Groq models', () {
    expect(
      ModelController.models.containsKey(ModelController.groqModel),
      isTrue,
    );
    expect(
      ModelController.models[ModelController.groqModel],
      'Groq GPT-OSS 120B',
    );
    expect(
      ModelController.models.containsKey(ModelController.groqModelFast),
      isTrue,
    );
    expect(
      ModelController.models[ModelController.groqModelFast],
      'Groq GPT-OSS 20B',
    );
    expect(ModelController.isGroqModel(ModelController.groqModel), isTrue);
    expect(
      ModelController.isGroqModel(ModelController.groqModelFast),
      isTrue,
    );
    // The fallback chain swaps between the two Groq models.
    expect(
      ModelController.otherGroqModel(ModelController.groqModel),
      ModelController.groqModelFast,
    );
    expect(
      ModelController.otherGroqModel(ModelController.groqModelFast),
      ModelController.groqModel,
    );
  });

  test('default model is still the Gemini lite model', () {
    expect(ModelController.defaultModel, 'gemini-3.5-flash-lite');
    expect(ModelController.isGroqModel(ModelController.defaultModel), isFalse);
    expect(ModelController.isGroqModel(ModelController.groqModel), isTrue);
  });
}
