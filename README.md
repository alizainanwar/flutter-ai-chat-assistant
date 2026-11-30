# AI Chat Assistant — Flutter + Gemini

Chat with Google Gemini AI in a clean, minimal Flutter app.

## Features
- Chat UI with user / assistant message bubbles
- Gemini AI replies (from Day 2) — free key is built into the code, so the app works out of the box
- Upload an image and ask Gemini about it — gallery picker, preview before sending, image shown in the chat (tap to zoom)
- Premium Dark Blue UI — dark background, white AI bubbles, blue user bubbles, blue accents, animated messages, typing dots, timestamps
- Chat history saved locally (from Day 3)
- Sidebar with many chats, ChatGPT style — New chat, switch between chats, delete a chat; each chat saved separately, title from its first message
- Delete chat, typing indicator

## 4-Day Plan
- [x] **Day 1:** Project setup, ChatMessage model, chat UI (Stateless + GetX, custom widgets)
- [x] **Day 2:** Gemini API service + real AI replies (key built into the code — see Setup)
- [x] **Day 3:** Local storage (GetStorage) — chat history persists
- [ ] **Day 4:** Suggested prompts, polish, final README

## Architecture
- Screens are `StatelessWidget` only
- State in GetX controllers with dependency injection (`Get.put`)
- Repeated UI built as custom reusable widgets first (`MessageBubble`, `ChatInput`)

## Setup
1. No setup needed — the free Gemini API key is already in the code (`GeminiService` in `lib/services/gemini_service.dart`), so the app works out of the box. To use a different key, replace the key parts in that file.
2. `flutter pub get` then `flutter run`

> Note: this repo is public, so the built-in key is visible to anyone. If it gets abused, delete it in Google AI Studio and replace the value in the code.
