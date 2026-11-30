import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/chat_controller.dart';
import '../theme/app_theme.dart';

/// Sidebar with all chats, ChatGPT style: New chat button + chat list.
/// Tap a chat to open it, trash icon to delete it.
/// Custom reusable widget; all state lives in ChatController.
///
/// Used two ways: as a slide-over [ChatDrawer] on phones, and docked on
/// the left on wide screens (desktop/web). When docked, selecting a chat
/// must NOT close anything, so [closeOnSelect] is false there.
class ChatSidebar extends StatelessWidget {
  const ChatSidebar({super.key, this.closeOnSelect = true});

  final bool closeOnSelect;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<ChatController>();
    final colors = AppColors.of(context);
    return Container(
      color: colors.background,
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(color: colors.border, width: 1),
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: FilledButton.icon(
                onPressed: () {
                  c.newChat();
                  if (closeOnSelect) Get.back();
                },
                icon: const Icon(Icons.add, size: 20),
                label: const Text('New chat'),
                style: FilledButton.styleFrom(
                  backgroundColor: colors.accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                'Chats',
                style: TextStyle(
                  color: colors.muted,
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
                      leading: Icon(
                        Icons.chat_bubble_outline,
                        size: 20,
                        color: colors.muted,
                      ),
                      title: Text(
                        session.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.text,
                          fontSize: 14,
                        ),
                      ),
                      selected: isActive,
                      selectedTileColor: colors.selectedTile,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, size: 19),
                        color: colors.muted,
                        tooltip: 'Delete chat',
                        onPressed: () => c.deleteChat(session.id),
                      ),
                      onTap: () {
                        c.switchChat(session.id);
                        if (closeOnSelect) Get.back();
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

/// Slide-over sidebar for phones (narrow screens).
class ChatDrawer extends StatelessWidget {
  const ChatDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.of(context).background,
      child: const ChatSidebar(),
    );
  }
}
