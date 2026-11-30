import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/chat_controller.dart';

/// Sidebar with all chats, ChatGPT style: New chat button + chat list.
/// Tap a chat to open it, trash icon to delete it.
/// Custom reusable widget; all state lives in ChatController.
class ChatDrawer extends StatelessWidget {
  const ChatDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<ChatController>();
    return Drawer(
      backgroundColor: const Color(0xFF12101F),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: FilledButton.icon(
                onPressed: () {
                  c.newChat();
                  Get.back();
                },
                icon: const Icon(Icons.add, size: 20),
                label: const Text('New chat'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF7C3AED),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                'Chats',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              child: Obx(() {
                // Read observables here, in the Obx builder — not inside
                // the ListView itemBuilder below (GetX tracking gotcha).
                final list = c.sessions.toList();
                final activeId = c.activeSessionId.value;
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final session = list[index];
                    final isActive = session.id == activeId;
                    return ListTile(
                      leading: const Icon(
                        Icons.chat_bubble_outline,
                        size: 20,
                        color: Colors.white70,
                      ),
                      title: Text(
                        session.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                      selected: isActive,
                      selectedTileColor: Colors.white.withOpacity(0.08),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, size: 19),
                        color: Colors.white54,
                        tooltip: 'Delete chat',
                        onPressed: () => c.deleteChat(session.id),
                      ),
                      onTap: () {
                        c.switchChat(session.id);
                        Get.back();
                      },
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
