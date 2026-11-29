import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/chat_message.dart';
import '../services/gemini_service.dart';

/// Holds the chat state. Day 2: real replies from the Gemini API service.
class ChatController extends GetxController {
  final _gemini = Get.find<GeminiService>();

  final messages = <ChatMessage>[].obs;
  final inputController = TextEditingController();
  final isTyping = false.obs;

  @override
  void onInit() {
    super.onInit();
    messages.add(
      ChatMessage(
        text: 'Hello! I am your AI assistant. Ask me anything.',
        isUser: false,
      ),
    );
  }

  void sendMessage() {
    final text = inputController.text.trim();
    if (text.isEmpty) return;
    inputController.clear();
    final history = List<ChatMessage>.from(messages);
    messages.add(ChatMessage(text: text, isUser: true));
    _askGemini(text, history);
  }

  /// Asks Gemini for a reply. Typing indicator stays on until done.
  Future<void> _askGemini(String text, List<ChatMessage> history) async {
    isTyping.value = true;
    try {
      final reply = await _gemini.sendMessage(text, history);
      messages.add(ChatMessage(text: reply, isUser: false));
    } catch (_) {
      messages.add(
        ChatMessage(
          text:
              'Sorry, I could not reach Gemini right now. Please check your API key and internet connection, then try again.',
          isUser: false,
        ),
      );
    } finally {
      isTyping.value = false;
    }
  }

  void clearChat() {
    messages.clear();
    messages.add(
      ChatMessage(
        text: 'Chat cleared. Ask me anything.',
        isUser: false,
      ),
    );
  }

  @override
  void onClose() {
    inputController.dispose();
    super.onClose();
  }
}
