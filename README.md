# AI Chat Assistant — Flutter + Gemini

Chat with Google Gemini AI in a clean, minimal Flutter app.

## Features
- Chat UI with user / assistant message bubbles
- Gemini AI replies (from Day 2, needs a free Gemini API key)
- Chat history saved locally (from Day 3)
- Clear chat, typing indicator

## 4-Day Plan
- [x] **Day 1:** Project setup, ChatMessage model, chat UI (Stateless + GetX, custom widgets)
- [x] **Day 2:** Gemini API service + real AI replies (needs API key — see Setup)
- [ ] **Day 3:** Local storage (GetStorage) — chat history persists
- [ ] **Day 4:** Suggested prompts, polish, final README

## Architecture
- Screens are `StatelessWidget` only
- State in GetX controllers with dependency injection (`Get.put`)
- Repeated UI built as custom reusable widgets first (`MessageBubble`, `ChatInput`)

## Setup
1. Get a free Gemini API key from Google AI Studio.
2. Paste it into `GeminiService.apiKey` in `lib/services/gemini_service.dart` (never commit a real key).
3. `flutter pub get` then `flutter run`
