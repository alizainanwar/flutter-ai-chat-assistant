import 'package:flutter_ai_chat_assistant/services/ai_fallback.dart';
import 'package:flutter_ai_chat_assistant/services/groq_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

/// Automatic provider fallback chain: a rate limit (429) or overload
/// (503) from one provider retries the same request with the next
/// provider in the chain, at most two retries. The failing providers
/// are simulated here — no network is used in this file.
void main() {
  test('falls back when the first provider hits a 429', () async {
    var fallbackRan = false;
    final reply = await askWithFallback([
      () => throw GroqApiException(429, 'rate limited'),
      () async {
        fallbackRan = true;
        return 'OK';
      },
    ]);
    expect(fallbackRan, isTrue);
    expect(reply.usedFallback, isTrue);
    expect(reply.text, 'OK');
  });

  test('falls back when the first provider is overloaded (503)', () async {
    final reply = await askWithFallback([
      () => throw GroqApiException(503, 'overloaded'),
      () async => 'OK',
    ]);
    expect(reply.usedFallback, isTrue);
    expect(reply.text, 'OK');
  });

  test('walks the whole chain when two providers are limited', () async {
    final ran = <int>[];
    final reply = await askWithFallback([
      () {
        ran.add(1);
        throw GroqApiException(429, 'rate limited');
      },
      () {
        ran.add(2);
        throw GroqApiException(503, 'overloaded');
      },
      () async {
        ran.add(3);
        return 'OK';
      },
    ]);
    expect(ran, [1, 2, 3]);
    expect(reply.usedFallback, isTrue);
    expect(reply.text, 'OK');
  });

  test('does not fall back on other errors', () async {
    var fallbackRan = false;
    await expectLater(
      askWithFallback([
        () => throw GroqApiException(400, 'bad request'),
        () async {
          fallbackRan = true;
          return 'OK';
        },
      ]),
      throwsA(isA<GroqApiException>()),
    );
    expect(fallbackRan, isFalse);
  });

  test('a non-retryable error mid-chain stops the chain', () async {
    final ran = <int>[];
    await expectLater(
      askWithFallback([
        () {
          ran.add(1);
          throw GroqApiException(429, 'rate limited');
        },
        () {
          ran.add(2);
          throw GroqApiException(400, 'bad request');
        },
        () async {
          ran.add(3);
          return 'OK';
        },
      ]),
      throwsA(isA<GroqApiException>()),
    );
    expect(ran, [1, 2]);
  });

  test('rethrows when every provider in the chain fails', () async {
    await expectLater(
      askWithFallback([
        () => throw GroqApiException(429, 'rate limited'),
        () => throw GroqApiException(503, 'overloaded'),
        () => throw GroqApiException(429, 'rate limited'),
      ]),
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
    final reply = await askWithFallback([
      () async => 'hello',
      () async => 'backup',
    ]);
    expect(reply.usedFallback, isFalse);
    expect(reply.text, 'hello');
  });
}
