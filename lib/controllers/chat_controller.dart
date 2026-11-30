import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../models/chat_message.dart';
import '../models/chat_session.dart';
import '../services/gemini_service.dart';

/// Holds the chat state.
/// Day 2: real replies from the Gemini API service.
/// Day 3: chat history saved with GetStorage, so messages survive restarts.
/// Sidebar (30 Nov): many chats, ChatGPT style — each chat has its own
/// title and messages, all saved separately in GetStorage.
class ChatController extends GetxController {
  final _gemini = Get.find<GeminiService>();
  final _storage = GetStorage();

  static const _sessionsKey = 'chat_sessions';
  static const _oldHistoryKey = 'chat_history';

  /// All chats, newest first. The screen only watches [messages].
  final sessions = <ChatSession>[].obs;
  final activeSessionId = ''.obs;

  /// Messages of the active chat — what the screen shows.
  final messages = <ChatMessage>[].obs;
  final inputController = TextEditingController();
  final isTyping = false.obs;

  @override
  void onInit() {
    super.onInit();
    if (!_loadSessions()) {
      sessions.add(_freshSession());
    }
    final active = sessions.first;
    activeSessionId.value = active.id;
    messages.assignAll(active.messages);
    _saveSessions();
  }

  ChatSession _freshSession() => ChatSession(
        id: _newId(),
        title: 'New chat',
        messages: [_welcomeMessage()],
      );

  ChatMessage _welcomeMessage() => ChatMessage(
        text: 'Hello! I am your AI assistant. Ask me anything.',
        isUser: false,
      );

  String _newId() => DateTime.now().millisecondsSinceEpoch.toString();

  /// Title from the first user message, one line, max 30 chars.
  String _titleFrom(String? text) {
    final clean = (text ?? '').replaceAll('\n', ' ').trim();
    if (clean.isEmpty) return 'New chat';
    return clean.length <= 30 ? clean : '${clean.substring(0, 30)}…';
  }

  ChatSession? _findSession(String id) {
    for (final s in sessions) {
      if (s.id == id) return s;
    }
    return null;
  }

  ChatSession? _activeSession() => _findSession(activeSessionId.value);

  /// Loads saved chats. Returns true if any were found.
  /// Migrates the old Day 3 single history into one chat.
  bool _loadSessions() {
    try {
      final saved = _storage.read<List>(_sessionsKey);
      if (saved != null && saved.isNotEmpty) {
        final loaded = saved
            .map(
              (e) => ChatSession.fromMap(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList();
        if (loaded.isEmpty) return false;
        sessions.assignAll(loaded);
        return true;
      }
    } catch (_) {
      // Fall through to the Day 3 migration below.
    }
    try {
      final old = _storage.read<List>(_oldHistoryKey);
      if (old == null || old.isEmpty) return false;
      final oldMessages = old
          .map(
            (e) => ChatMessage.fromMap(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList();
      if (oldMessages.isEmpty) return false;
      String? firstUserText;
      for (final m in oldMessages) {
        if (m.isUser) {
          firstUserText = m.text;
          break;
        }
      }
      sessions.add(
        ChatSession(
          id: _newId(),
          title: _titleFrom(firstUserText),
          messages: oldMessages,
        ),
      );
      _storage.remove(_oldHistoryKey);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Copies the active chat's messages into its session, then saves all.
  void _saveSessions() {
    final active = _activeSession();
    if (active != null) {
      active.messages
        ..clear()
        ..addAll(messages);
    }
    _storage.write(
      _sessionsKey,
      sessions.map((s) => s.toMap()).toList(),
    );
  }

  /// Starts a fresh chat and makes it active.
  void newChat() {
    _saveSessions();
    final session = _freshSession();
    sessions.insert(0, session);
    activeSessionId.value = session.id;
    messages.assignAll(session.messages);
    _saveSessions();
  }

  /// Switches to another chat from the sidebar.
  void switchChat(String id) {
    if (id == activeSessionId.value) return;
    final target = _findSession(id);
    if (target == null) return;
    _saveSessions();
    activeSessionId.value = id;
    messages.assignAll(target.messages);
  }

  /// Deletes one chat. Deleting the last chat starts a fresh one.
  void deleteChat(String id) {
    sessions.removeWhere((s) => s.id == id);
    if (sessions.isEmpty) {
      final session = _freshSession();
      sessions.add(session);
      activeSessionId.value = session.id;
      messages.assignAll(session.messages);
    } else if (id == activeSessionId.value) {
      final next = sessions.first;
      activeSessionId.value = next.id;
      messages.assignAll(next.messages);
    }
    _saveSessions();
  }

  /// Deletes the chat that is open right now.
  void deleteCurrentChat() => deleteChat(activeSessionId.value);

  void sendMessage() {
    final text = inputController.text.trim();
    if (text.isEmpty) return;
    inputController.clear();
    final active = _activeSession();
    // First user message in this chat becomes its sidebar title.
    if (active != null &&
        active.title == 'New chat' &&
        !messages.any((m) => m.isUser)) {
      active.title = _titleFrom(text);
    }
    final history = List<ChatMessage>.from(messages);
    messages.add(ChatMessage(text: text, isUser: true));
    _saveSessions();
    _askGemini(text, history);
  }

  /// Asks Gemini for a reply. Typing indicator stays on until done.
  Future<void> _askGemini(String text, List<ChatMessage> history) async {
    isTyping.value = true;
    try {
      final reply = await _gemini.sendMessage(text, history);
      messages.add(ChatMessage(text: reply, isUser: false));
    } catch (_) {
      messages.add(
        ChatMessage(
          text:
              'Sorry, I could not reach Gemini right now. Please check your API key and internet connection, then try again.',
          isUser: false,
        ),
      );
    } finally {
      isTyping.value = false;
      _saveSessions();
    }
  }

  @override
  void onClose() {
    inputController.dispose();
    super.onClose();
  }
}
