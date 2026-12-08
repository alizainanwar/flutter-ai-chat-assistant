import 'package:flutter_ai_chat_assistant/services/ai_fallback.dart';
import 'package:flutter_ai_chat_assistant/services/groq_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

/// Automatic provider fallback: a rate limit (429) or overload (503)
/// from the selected provider retries the same request once with the
/// other provider. The failing provider is simulated here — no
/// network is used in this file.
void main() {
  test('falls back when the first provider hits a 429', () async {
    var fallbackRan = false;
    final reply = await askWithFallback(
      primary: () => throw GroqApiException(429, 'rate limited'),
      fallback: () async {
        fallbackRan = true;
        return 'OK';
      },
    );
    expect(fallbackRan, isTrue);
    expect(reply.usedFallback, isTrue);
    expect(reply.text, 'OK');
  });

  test('falls back when the first provider is overloaded (503)', () async {
    final reply = await askWithFallback(
      primary: () => throw GroqApiException(503, 'overloaded'),
      fallback: () async => 'OK',
    );
    expect(reply.usedFallback, isTrue);
    expect(reply.text, 'OK');
  });

  test('does not fall back on other errors', () async {
    var fallbackRan = false;
    await expectLater(
      askWithFallback(
        primary: () => throw GroqApiException(400, 'bad request'),
        fallback: () async {
          fallbackRan = true;
          return 'OK';
        },
      ),
      throwsA(isA<GroqApiException>()),
    );
    expect(fallbackRan, isFalse);
  });

  test('rethrows when the fallback also fails', () async {
    await expectLater(
      askWithFallback(
        primary: () => throw GroqApiException(429, 'rate limited'),
        fallback: () => throw GroqApiException(503, 'overloaded'),
      ),
      throwsA(isA<GroqApiException>()),
    );
  });

  test('detects Gemini-style rate-limit and overload messages', () {
    expect(
      isRateLimitOrOverload(
        GenerativeAIException('Server Error [503]: overloaded'),
      ),
      isTrue,
    );
    expect(
      isRateLimitOrOverload(
        GenerativeAIException('Quota exceeded for quota metric'),
      ),
      isTrue,
    );
    expect(
      isRateLimitOrOverload(
        GenerativeAIException(
          'The model is overloaded. Please try again later.',
        ),
      ),
      isTrue,
    );
    expect(isRateLimitOrOverload(Exception('boom')), isFalse);
    expect(isRateLimitOrOverload(GroqApiException(200, 'ok')), isFalse);
  });

  test('passes the primary reply through untouched', () async {
    final reply = await askWithFallback(
      primary: () async => 'hello',
      fallback: () async => 'backup',
    );
    expect(reply.usedFallback, isFalse);
    expect(reply.text, 'hello');
  });
}
