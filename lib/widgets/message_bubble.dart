
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart';

import '../models/chat_message.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble(this.message, {super.key});

  final ChatMessage message;

  static const Color bg = Color(0xFF0B1220);
  static const Color aiCard = Color(0xFF141E2F);
  static const Color blue = Color(0xFF2563EB);
  static const Color muted = Color(0xFF94A3B8);

  String _time(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';

  void _showImage(BuildContext context) {
    Get.dialog(
      Dialog(
        backgroundColor: const Color(0xFF0B0F19),
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: InteractiveViewer(
            child: Image.memory(
              message.imageBytes!,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final maxWidth = MediaQuery.of(context).size.width > 700
        ? 580.0
        : MediaQuery.of(context).size.width * 0.82;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 9,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment:
              isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (!isUser) ...[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: blue.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: blue.withValues(alpha: 0.35),
                  ),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Color(0xFF60A5FA),
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
            ],

            Flexible(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: isUser ? blue : aiCard,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(19),
                      topRight: const Radius.circular(19),
                      bottomLeft: Radius.circular(isUser ? 19 : 5),
                      bottomRight: Radius.circular(isUser ? 5 : 19),
                    ),
                    border: isUser
                        ? null
                        : Border.all(
                            color: const Color(0xFF27364C),
                            width: 1,
                          ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (message.hasImage)
                        GestureDetector(
                          onTap: () => _showImage(context),
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(13),
                              child: Image.memory(
                                message.imageBytes!,
                                width: 260,
                                height: 190,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),

                      if (message.text.isNotEmpty)
                        SelectableText(
                          message.text,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            height: 1.6,
                            fontWeight: FontWeight.w400,
                          ),
                        ),

                      const SizedBox(height: 10),

                      Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (!isUser)
                            InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () {
                                Clipboard.setData(
                                  ClipboardData(text: message.text),
                                );
                                Get.snackbar(
                                  'Copied',
                                  'Message copied to clipboard',
                                  snackPosition: SnackPosition.BOTTOM,
                                  backgroundColor: aiCard,
                                  colorText: Colors.white,
                                  margin: const EdgeInsets.all(12),
                                  duration: const Duration(seconds: 2),
                                );
                              },
                              child: const Padding(
                                padding: EdgeInsets.all(4),
                                child: Icon(
                                  Icons.copy_rounded,
                                  size: 14,
                                  color: muted,
                                ),
                              ),
                            ),

                          const SizedBox(width: 5),

                          Text(
                            _time(message.time),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.58),
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            if (isUser) const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}
