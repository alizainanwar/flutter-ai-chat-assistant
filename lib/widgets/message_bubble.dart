import 'package:flutter/material.dart';

import '../models/chat_message.dart';

/// One chat bubble, clean solid style — no gradients.
/// User messages on the right (solid violet),
/// assistant messages on the left (solid dark grey).
class MessageBubble extends StatelessWidget {
  const MessageBubble(this.message, {super.key});

  final ChatMessage message;

  static const _userColor = Color(0xFF7C3AED);
  static const _assistantColor = Color(0xFF1F2126);
  static const _assistantBorder = Color(0xFF2E3038);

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
        border: isUser
            ? null
            : Border.all(color: _assistantBorder),
      ),
      child: Column(
        crossAxisAlignment:
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message.text,
            style: TextStyle(
              color: isUser ? Colors.white : const Color(0xFFF1F5F9),
              fontSize: 15,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _time(message.time),
            style: TextStyle(
              color: isUser
                  ? Colors.white.withOpacity(0.7)
                  : Colors.white.withOpacity(0.45),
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
