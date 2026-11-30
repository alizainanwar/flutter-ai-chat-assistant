import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../models/chat_message.dart';
import '../services/gemini_service.dart';

/// Holds the chat state.
/// Day 2: real replies from the Gemini API service.
/// Day 3: chat history saved with GetStorage, so messages survive restarts.
class ChatController extends GetxController {
  final _gemini = Get.find<GeminiService>();
  final _storage = GetStorage();

  static const _historyKey = 'chat_history';

  final messages = <ChatMessage>[].obs;
  final inputController = TextEditingController();
  final isTyping = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Welcome message only when there is no saved history.
    if (!_loadMessages()) {
      messages.add(
        ChatMessage(
          text: 'Hello! I am your AI assistant. Ask me anything.',
          isUser: false,
        ),
      );
    }
  }

  /// Loads saved messages. Returns true if any were found.
  bool _loadMessages() {
    try {
      final saved = _storage.read<List>(_historyKey);
      if (saved == null || saved.isEmpty) return false;
      final loaded = saved
          .map((e) => ChatMessage.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
      if (loaded.isEmpty) return false;
      messages.assignAll(loaded);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Saves the current messages after every change.
  void _saveMessages() {
    _storage.write(
      _historyKey,
      messages.map((m) => m.toMap()).toList(),
    );
  }

  void sendMessage() {
    final text = inputController.text.trim();
    if (text.isEmpty) return;
    inputController.clear();
    final history = List<ChatMessage>.from(messages);
    messages.add(ChatMessage(text: text, isUser: true));
    _saveMessages();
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
      _saveMessages();
    }
  }

  void clearChat() {
    messages.clear();
    // Clear chat also clears the saved history.
    _storage.remove(_historyKey);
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
