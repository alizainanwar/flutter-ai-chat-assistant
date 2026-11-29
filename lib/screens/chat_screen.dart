import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/chat_controller.dart';
import '../widgets/api_key_dialog.dart';
import '../widgets/chat_input.dart';
import '../widgets/message_bubble.dart';

/// Main chat screen. Stateless — all state lives in ChatController.
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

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
        title: const Text('AI Chat Assistant'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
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
      body: Column(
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
                    return const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text(
                        'Assistant is typing...',
                        style: TextStyle(color: Colors.grey),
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
    );
  }
}
