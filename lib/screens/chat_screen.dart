import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/chat_controller.dart';
import '../widgets/chat_drawer.dart';
import '../widgets/chat_input.dart';
import '../widgets/message_bubble.dart';

/// Main chat screen, Premium Dark Blue style — no gradients.
/// White AI bubbles, blue user bubbles.
/// Stateless — all state lives in ChatController.
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<ChatController>();
    return Scaffold(
      drawer: const ChatDrawer(),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF0F1115),
        foregroundColor: Colors.white,
        shape: const Border(
          bottom: BorderSide(color: Color(0xFF1F232B), width: 1),
        ),
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF2563EB),
              ),
              child: const Icon(
                Icons.auto_awesome,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'AI Chat Assistant',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete chat',
            onPressed: c.deleteCurrentChat,
          ),
        ],
      ),
      body: Container(
        color: const Color(0xFF0F1115),
        child: Column(
          children: [
            Expanded(
              child: Obx(
                () => ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount:
                      c.messages.length + (c.isTyping.value ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == c.messages.length) {
                      return const Padding(
                        padding: EdgeInsets.only(
                          left: 48,
                          top: 4,
                          bottom: 4,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _TypingDots(),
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
              onPickImage: c.pickImage,
              onClearImage: c.clearPendingImage,
              pendingImage: c.pendingImage,
            ),
          ],
        ),
      ),
    );
  }
}

/// Three bouncing dots shown while the assistant is typing.
class _TypingDots extends StatefulWidget {
  const _TypingDots();

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _dot(double delay) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress = (_controller.value + delay) % 1.0;
        final dy = -5 * math.sin(progress * math.pi);
        return Transform.translate(
          offset: Offset(0, dy),
          child: child,
        );
      },
      child: Container(
        width: 7,
        height: 7,
        decoration: const BoxDecoration(
          color: Color(0xFF2563EB),
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _dot(0.0),
          const SizedBox(width: 5),
          _dot(0.2),
          const SizedBox(width: 5),
          _dot(0.4),
        ],
      ),
    );
  }
}
