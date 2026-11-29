import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/chat_controller.dart';
import '../widgets/api_key_dialog.dart';
import '../widgets/chat_input.dart';
import '../widgets/message_bubble.dart';

/// Main chat screen, Glass Gradient style.
/// Stateless — all state lives in ChatController.
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  static const _backgroundGradient = LinearGradient(
    colors: [
      Color(0xFFEDE9FE),
      Color(0xFFDBEAFE),
      Color(0xFFFCE7F3),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const _appBarGradient = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  void _showApiKeyDialog(BuildContext context, ChatController c) {
    showDialog(
      context: context,
      builder: (_) => ApiKeyDialog(
        onSave: c.saveApiKey,
        currentKey: c.savedKey,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<ChatController>();
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: _appBarGradient),
        ),
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.2),
                border: Border.all(
                  color: Colors.white.withOpacity(0.4),
                ),
              ),
              child: const Icon(
                Icons.auto_awesome,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Chat Assistant',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Powered by Gemini',
                  style: TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.key_outlined),
            tooltip: 'Gemini API key',
            onPressed: () => _showApiKeyDialog(context, c),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Clear chat',
            onPressed: c.clearChat,
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: _backgroundGradient),
        child: Column(
          children: [
            Obx(
              () => c.hasApiKey.value
                  ? const SizedBox.shrink()
                  : InkWell(
                      onTap: () => _showApiKeyDialog(context, c),
                      child: Container(
                        width: double.infinity,
                        color: Colors.amber.shade100,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.key_outlined, size: 18),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Gemini API key missing — tap here to add it',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
            Expanded(
              child: Obx(
                () => ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: c.messages.length + (c.isTyping.value ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == c.messages.length) {
                      return Padding(
                        padding: const EdgeInsets.only(
                          left: 48,
                          top: 4,
                          bottom: 4,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Text(
                              'Assistant is typing...',
                              style: TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                    return MessageBubble(c.messages[index]);
                  },
                ),
              ),
            ),
            ChatInput(
              controller: c.inputController,
              onSend: c.sendMessage,
            ),
          ],
        ),
      ),
    );
  }
}
