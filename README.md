# AI Chat Assistant — Flutter + Gemini

Chat with Google Gemini AI in a clean, minimal Flutter app.

## Features
- Chat UI with user / assistant message bubbles
- Gemini AI replies (from Day 2) — key is entered inside the app (key icon, top right) and saved on the device only, never in code
- Chat history saved locally (from Day 3)
- Clear chat, typing indicator

## 4-Day Plan
- [x] **Day 1:** Project setup, ChatMessage model, chat UI (Stateless + GetX, custom widgets)
- [x] **Day 2:** Gemini API service + real AI replies (key entered in the app — see Setup)
- [ ] **Day 3:** Local storage (GetStorage) — chat history persists
- [ ] **Day 4:** Suggested prompts, polish, final README

## Architecture
- Screens are `StatelessWidget` only
- State in GetX controllers with dependency injection (`Get.put`)
- Repeated UI built as custom reusable widgets first (`MessageBubble`, `ChatInput`)

## Setup
1. Get a free Gemini API key from Google AI Studio.
2. Run the app, tap the key icon (top right) and paste the key. It is saved on your device only (GetStorage) — never in code, never committed to GitHub.
3. `flutter pub get` then `flutter run`
