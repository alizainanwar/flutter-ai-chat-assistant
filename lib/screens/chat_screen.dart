
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/chat_controller.dart';
import '../widgets/chat_drawer.dart';
import '../widgets/chat_input.dart';
import '../widgets/message_bubble.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  static const Color bg = Color(0xFF0B0F19);
  static const Color surface = Color(0xFF111827);
  static const Color border = Color(0xFF202B3D);
  static const Color primary = Color(0xFF3B82F6);

  @override
  Widget build(BuildContext context) {
    final c = Get.find<ChatController>();

    return Scaffold(
      backgroundColor: bg,
      drawer: const ChatDrawer(),

      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: bg,
        foregroundColor: Colors.white,
        centerTitle: false,
        shape: const Border(
          bottom: BorderSide(color: border, width: 1),
        ),

        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: primary.withValues(alpha: 0.35),
                ),
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: Color(0xFF60A5FA),
                size: 22,
              ),
            ),

            const SizedBox(width: 12),

            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'AI Assistant',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.2,
                  ),
                ),
                SizedBox(height: 3),
                Row(
                  children: [
                    Icon(
                      Icons.circle,
                      size: 7,
                      color: Color(0xFF22C55E),
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Ready to help you',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF94A3B8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),

        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Container(
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: border),
              ),
              child: IconButton(
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFF94A3B8),
                  size: 21,
                ),
                tooltip: 'Delete chat',
                onPressed: c.deleteCurrentChat,
              ),
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Obx(
                () => ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    12, 18, 12, 16,
                  ),
                  itemCount:
                      c.messages.length + (c.isTyping.value ? 1 : 0),

                  itemBuilder: (context, index) {
                    if (index == c.messages.length) {
                      return const Padding(
                        padding: EdgeInsets.only(
                          left: 8,
                          top: 10,
                          bottom: 10,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _TypingDots(),
                        ),
                      );
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: MessageBubble(c.messages[index]),
                    );
                  },
                ),
              ),
            ),

            Container(
              decoration: const BoxDecoration(
                color: bg,
                border: Border(
                  top: BorderSide(
                    color: border,
                    width: 1,
                  ),
                ),
              ),
              child: ChatInput(
                controller: c.inputController,
                onSend: c.sendMessage,
                onPickImage: c.pickImage,
                onClearImage: c.clearPendingImage,
                pendingImage: c.pendingImage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Modern animated typing indicator.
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
      duration: const Duration(milliseconds: 1000),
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
        final progress =
            (_controller.value + delay) % 1.0;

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
          color: Color(0xFF60A5FA),
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 17,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF151F30),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF293B55),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _dot(0.0),
          const SizedBox(width: 6),
          _dot(0.2),
          const SizedBox(width: 6),
          _dot(0.4),
        ],
      ),
    );
  }
}
