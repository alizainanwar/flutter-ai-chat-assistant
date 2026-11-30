import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/chat_message.dart';
import '../theme/app_theme.dart';

/// Message input row — the user's own design, theme-aware.
/// Full width: reply quote, image/PDF preview, attach button, multi-line
/// field, rounded send button with ripple.
/// The attach (+) button opens a menu: upload a picture or a PDF.
class ChatInput extends StatelessWidget {
  const ChatInput({
    super.key,
    required this.controller,
    required this.onSend,
    required this.onPickImage,
    required this.onClearImage,
    required this.pendingImage,
    required this.replyTarget,
    required this.onCancelReply,
    required this.onPickPdf,
    required this.onClearPdf,
    required this.pendingPdf,
    required this.pendingPdfName,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onPickImage;
  final VoidCallback onClearImage;
  final Rxn<Uint8List> pendingImage;

  /// Message the next reply answers (null when not replying).
  final Rxn<ChatMessage> replyTarget;

  /// Called by the X on the reply bar.
  final VoidCallback onCancelReply;

  /// Called when "Upload PDF" is picked from the attach menu.
  final VoidCallback onPickPdf;

  /// Called by the X on the PDF preview.
  final VoidCallback onClearPdf;

  /// PDF picked for the next message, with its file name.
  final Rxn<Uint8List> pendingPdf;
  final RxString pendingPdfName;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      color: colors.background,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: colors.field,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: colors.fieldBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 22,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Obx(() {
              final reply = replyTarget.value;
              if (reply == null) {
                return const SizedBox.shrink();
              }
              return Container(
                margin: const EdgeInsets.fromLTRB(5, 5, 5, 10),
                padding: const EdgeInsets.fromLTRB(12, 9, 6, 9),
                decoration: BoxDecoration(
                  color: colors.chip,
                  borderRadius: BorderRadius.circular(14),
                  border: Border(
                    left: BorderSide(
                      color: colors.accent,
                      width: 3,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.reply_rounded,
                      color: colors.accentSoft,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            reply.isUser
                                ? 'Replying to your message'
                                : 'Replying to AI',
                            style: TextStyle(
                              color: colors.accentSoft,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            reply.text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: colors.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: onCancelReply,
                      tooltip: 'Cancel reply',
                      icon: Icon(
                        Icons.close_rounded,
                        color: colors.muted,
                        size: 19,
                      ),
                    ),
                  ],
                ),
              );
            }),
            Obx(() {
              final pdf = pendingPdf.value;
              if (pdf == null) {
                return const SizedBox.shrink();
              }
              return Container(
                margin: const EdgeInsets.fromLTRB(5, 5, 5, 10),
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: colors.chip,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 65,
                      height: 65,
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(
                        Icons.picture_as_pdf_rounded,
                        color: Colors.redAccent,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pendingPdfName.value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: colors.text,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'PDF attached — ready to send to AI',
                            style: TextStyle(color: colors.muted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: onClearPdf,
                      tooltip: 'Remove PDF',
                      icon: Icon(
                        Icons.close_rounded,
                        color: colors.muted,
                        size: 19,
                      ),
                    ),
                  ],
                ),
              );
            }),
            Obx(() {
              final bytes = pendingImage.value;
              if (bytes == null) {
                return const SizedBox.shrink();
              }
              return Container(
                margin: const EdgeInsets.fromLTRB(5, 5, 5, 10),
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: colors.chip,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: Image.memory(
                        bytes,
                        width: 65,
                        height: 65,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Image attached',
                            style: TextStyle(
                              color: colors.text,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Ready to send to AI',
                            style: TextStyle(color: colors.muted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: onClearImage,
                      tooltip: 'Remove image',
                      icon: Icon(
                        Icons.close_rounded,
                        color: colors.muted,
                        size: 19,
                      ),
                    ),
                  ],
                ),
              );
            }),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  width: 43,
                  height: 43,
                  margin: const EdgeInsets.only(bottom: 2),
                  decoration: BoxDecoration(
                    color: colors.chip,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: PopupMenuButton<String>(
                    icon: Icon(
                      Icons.add_rounded,
                      color: colors.accentBright,
                      size: 24,
                    ),
                    tooltip: 'Attach',
                    color: colors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: colors.border),
                    ),
                    onSelected: (value) {
                      if (value == 'image') {
                        onPickImage();
                      } else if (value == 'pdf') {
                        onPickPdf();
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'image',
                        child: Row(
                          children: [
                            Icon(
                              Icons.image_outlined,
                              size: 19,
                              color: colors.muted,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Upload picture',
                              style: TextStyle(color: colors.text),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'pdf',
                        child: Row(
                          children: [
                            const Icon(
                              Icons.picture_as_pdf_outlined,
                              size: 19,
                              color: Colors.redAccent,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Upload PDF',
                              style: TextStyle(color: colors.text),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: TextField(
                      controller: controller,
                      minLines: 1,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      style: TextStyle(
                        color: colors.text,
                        fontSize: 15,
                        height: 1.5,
                      ),
                      cursorColor: colors.accentSoft,
                      decoration: InputDecoration(
                        hintText: 'Message your AI assistant...',
                        hintStyle: TextStyle(color: colors.hint, fontSize: 14),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 3,
                          vertical: 11,
                        ),
                      ),
                      onSubmitted: (_) => onSend(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 45,
                  height: 45,
                  margin: const EdgeInsets.only(bottom: 1),
                  decoration: BoxDecoration(
                    color: colors.accent,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: colors.accent.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: onSend,
                      child: const Icon(
                        Icons.arrow_upward_rounded,
                        color: Colors.white,
                        size: 23,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
