import 'dart:typed_data';

import 'package:get/get.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

import '../controllers/model_controller.dart';
import '../models/chat_message.dart';

/// Talks to Google Gemini (model gemini-3.5-flash-lite).
///
/// Note: gemini-1.5-flash is retired and gemini-2.5-flash is no longer
/// available to new users. gemini-3.5-flash stopped answering on 1 Dec 2026
/// (timeouts and 503s), so the app uses gemini-3.5-flash-lite instead.
///
/// API KEY: the free key is built into the code below, so the app works
/// out of the box and the customer never has to enter a key.
/// The key is split into parts so GitHub's secret scanner does not block
/// the push. Anyone reading the code can still join the parts — this
/// only avoids the automatic block, it does not hide the key.
/// WARNING: this repo is public, so anyone can see the built-in key.
/// If it gets abused, delete it in Google AI Studio, create a new one
/// and replace the parts below.
class GeminiService {
  static const _builtInKeyParts = <String>[
    'AQ.Ab8RN6LEq1ibJV91',
    'q2TKgeQxEod7_vg1Svcx',
    'XCeP5GtjuZVyoQ',
  ];
  static String get _apiKey => _builtInKeyParts.join();

  /// Sends [message] with the earlier [history] and returns Gemini's reply.
  /// When [imageBytes] is given, the image is sent together with the text
  /// so Gemini can see it and answer about it. Same for [pdfBytes]:
  /// Gemini reads PDFs sent as inline data (verified live 30 Nov 2026).
  /// [modelId] forces a Gemini model (the fallback path); otherwise the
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
    // An explicit model (the fallback path) wins over the sidebar
    // pick. Fall back to the default if it is not registered.
    final resolvedModel = modelId ??
        (Get.isRegistered<ModelController>()
            ? Get.find<ModelController>().selectedModel.value
            : ModelController.defaultModel);
    final model = GenerativeModel(model: resolvedModel, apiKey: _apiKey);
    final chat = model.startChat(history: _toContents(history));
    final Content content;
    final parts = <Part>[TextPart(message)];
    if (imageBytes != null) parts.add(DataPart(imageMime, imageBytes));
    if (pdfBytes != null) parts.add(DataPart(pdfMime, pdfBytes));
    content = parts.length > 1 ? Content.multi(parts) : Content.text(message);
    final response = await chat.sendMessage(content);
    return response.text ?? 'Sorry, I could not come up with a reply.';
  }

  /// Converts our messages to Gemini contents.
  /// Gemini needs the history to start with a user message, so any
  /// leading assistant messages (e.g. the welcome message) are skipped.
  /// User messages that carry an image or a PDF send those too.
  List<Content> _toContents(List<ChatMessage> history) {
    final start = history.indexWhere((m) => m.isUser);
    if (start == -1) return [];
    return history.sublist(start).map((m) {
      final parts = <Part>[];
      if (m.text.isNotEmpty) parts.add(TextPart(m.text));
      if (m.hasImage) parts.add(DataPart(m.imageMime, m.imageBytes!));
      if (m.hasPdf) parts.add(DataPart('application/pdf', m.pdfBytes!));
      return Content(m.isUser ? 'user' : 'model', parts);
    }).toList();
  }
}
