import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/chat_message.dart';

/// One chat bubble, Premium Dark Blue style — no gradients.
/// User messages on the right (solid blue),
/// assistant messages on the left (solid white).
class MessageBubble extends StatelessWidget {
  const MessageBubble(this.message, {super.key});

  final ChatMessage message;

  static const _userColor = Color(0xFF2563EB);
  static const _assistantColor = Colors.white;
  static const _assistantText = Color(0xFF111B21);
  static const _assistantTime = Color(0xFF667085);

  String _time(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final bubble = Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.78,
      ),
      decoration: BoxDecoration(
        color: isUser ? _userColor : _assistantColor,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(20),
          topRight: const Radius.circular(20),
          bottomLeft: Radius.circular(isUser ? 20 : 4),
          bottomRight: Radius.circular(isUser ? 4 : 20),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (message.hasImage)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GestureDetector(
                onTap: () => Get.dialog(
                  Dialog(
                    backgroundColor: Colors.black,
                    insetPadding: const EdgeInsets.all(16),
                    child: InteractiveViewer(
                      child: Image.memory(
                        message.imageBytes!,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    message.imageBytes!,
                    width: 220,
                    height: 180,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          if (message.text.isNotEmpty)
            Text(
              message.text,
              style: TextStyle(
                color: isUser ? Colors.white : _assistantText,
                fontSize: 15,
                height: 1.45,
              ),
            ),
          const SizedBox(height: 4),
          Text(
            _time(message.time),
            style: TextStyle(
              color: isUser
                  ? Colors.white.withValues(alpha: 0.7)
                  : _assistantTime,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );

    final Widget aligned;
    if (isUser) {
      aligned = Align(alignment: Alignment.centerRight, child: bubble);
    } else {
      aligned = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(left: 8, top: 4),
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: _userColor,
            ),
            child: const Icon(
              Icons.auto_awesome,
              color: Colors.white,
              size: 18,
            ),
          ),
          Flexible(child: bubble),
        ],
      );
    }

    // Slide + fade in when the message appears.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 14),
          child: child,
        ),
      ),
      child: aligned,
    );
  }
}
