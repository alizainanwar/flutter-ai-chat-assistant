import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/chat_message.dart';

/// Holds the chat state. Day 1: local demo replies only.
/// Day 2 wires this to the Gemini API service.
class ChatController extends GetxController {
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
    messages.add(ChatMessage(text: text, isUser: true));
    _demoReply();
  }

  /// Temporary demo reply until Gemini is connected on Day 2.
  Future<void> _demoReply() async {
    isTyping.value = true;
    await Future.delayed(const Duration(seconds: 1));
    isTyping.value = false;
    messages.add(
      ChatMessage(
        text:
            'Demo reply — connect the Gemini API key on Day 2 and I will answer for real.',
        isUser: false,
      ),
    );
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
