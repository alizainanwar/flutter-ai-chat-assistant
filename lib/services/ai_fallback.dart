import 'groq_service.dart';

/// Automatic provider fallback: when the selected AI provider fails
/// with a rate limit (429) or overload (503), the same request is
/// retried with the next provider in the chain instead of failing
/// the chat. Any other error is not retried.
///
/// The fallback never names a provider anywhere the user can see —
/// [ChatController] shows a generic note when it kicks in, and the
/// model picker keeps its existing display names.

/// Result of asking the AI with fallback: the reply text and whether
/// the fallback provider answered it.
typedef AiReply = ({String text, bool usedFallback});

/// True when [error] looks like a rate limit (429) or an overloaded
/// provider (503). Groq errors carry their HTTP status; the Gemini
/// SDK puts the status or the quota/overload words in its message
/// (e.g. 'Server Error [503]: ...', 'Quota exceeded...',
/// 'The model is overloaded...').
bool isRateLimitOrOverload(Object error) {
  if (error is GroqApiException) {
    return error.statusCode == 429 || error.statusCode == 503;
  }
  final text = error.toString().toLowerCase();
  return text.contains('429') ||
      text.contains('503') ||
      text.contains('resource_exhausted') ||
      text.contains('quota exceeded') ||
      text.contains('overloaded') ||
      text.contains('service unavailable');
}

/// Tries each attempt in order — the first is the selected provider,
/// the rest are its fallbacks. When an attempt fails with a rate
/// limit (429) or overload (503), the next attempt runs. Any other
/// error is rethrown immediately, and if every attempt fails with a
/// limit/overload the last error is rethrown — the caller then shows
/// its normal error message.
Future<AiReply> askWithFallback(
  List<Future<String> Function()> attempts,
) async {
  assert(attempts.isNotEmpty);
  Object? lastError;
  for (var i = 0; i < attempts.length; i++) {
    try {
      return (text: await attempts[i](), usedFallback: i > 0);
    } catch (e) {
      if (!isRateLimitOrOverload(e)) rethrow;
      lastError = e;
    }
  }
  throw lastError!;
}
