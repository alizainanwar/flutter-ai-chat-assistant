# AI Chat Assistant — Flutter + Gemini

Chat with Google Gemini AI in a clean, minimal Flutter app.

## Features
- Chat UI with user / assistant message bubbles
- Gemini AI replies (from Day 2) — free key is built into the code, so the app works out of the box
- Upload an image and ask Gemini about it — gallery picker, preview before sending, image shown in the chat (tap to zoom)
- Upload a PDF and ask Gemini about it — same + button, pick "Upload PDF" (max 10 MB); Gemini reads the PDF and answers about it, PDF shown as a card in the chat
- Professional dark navy UI — centered messages (max 580), full-width input, rounded cards, soft shadows, selectable text with a copy button on AI messages, animated messages, typing dots, timestamps, "AI Assistant — Ready to help you" header
- Dark / light themes — sun/moon button in the top bar switches between the dark navy theme and the white theme; the choice is saved, so the app reopens in the theme the customer picked
- Chat history saved locally (from Day 3)
- Reply to any message — tap the reply icon on a message (AI or your own), type your reply, and it goes with that message quoted; AI sees what you are replying to, and the quote stays saved with the chat
- Sidebar with many chats, ChatGPT style — New chat, switch between chats, rename a chat to any name, delete a chat; each chat saved separately, title from its first message. On wide screens it docks on the left and the chat adjusts beside it (toggle in the top bar, drag the edge to resize, double-click to reset); on phones it slides over as a drawer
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
