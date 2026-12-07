import 'package:flutter/material.dart';
import 'package:flutter_ai_chat_assistant/models/chat_message.dart';
import 'package:flutter_ai_chat_assistant/widgets/message_bubble.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

/// Bubbles hug their content up to a cap (480px max, or 85% of the
/// chat column when narrower): a short message gets a small bubble
/// that ends where the text ends, a long one wraps at the cap. The
/// user bubble sits on the RIGHT and the AI bubble on the LEFT, with
/// empty space on the opposite side so the sender is clear at a
/// glance. No avatar picture sits next to AI replies — just the
/// bubble, like the Muse chat. (The old "every bubble the same width"
/// rule was dropped 7 Dec 2026 — a short message in a full-width box
/// looked bad.)
void main() {
  Finder bubbleBox(Color color) => find.byWidgetPredicate(
    (w) =>
        w is Container &&
        w.decoration is BoxDecoration &&
        (w.decoration as BoxDecoration).color == color,
  );

  Future<void> pumpBubble(
    WidgetTester tester,
    MessageBubble bubble, {
    required Size size,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(GetMaterialApp(home: Scaffold(body: bubble)));
    await tester.pumpAndSettle();
  }

  const userColor = Color(0xFF2563EB);
  const aiColor = Color(0xFFF8FAFC);
  const longText =
      'Object-Oriented Programming (OOP) is a programming paradigm '
      'based on the concept of objects, which can contain data and code. '
      'The goal of OOP is to mirror real-world entities in code, making '
      'software more modular, reusable, and easier to maintain.';

  testWidgets('short user bubble is small and right-aligned at desktop',
      (tester) async {
    await pumpBubble(
      tester,
      MessageBubble(
        ChatMessage(text: 'Hello', isUser: true),
        onReply: () {},
        onDelete: () {},
      ),
      size: const Size(1200, 900),
    );

    final box = bubbleBox(userColor);
    expect(box, findsOneWidget);
    final width = tester.getSize(box).width;

    // Hugs the short text — far below the 480 cap.
    expect(width, lessThan(200));
    // Right edge at the column's right edge (minus the 12px padding
    // and the 4px trailing spacer after a user bubble).
    expect(tester.getTopRight(box).dx, moreOrLessEquals(1200 - 12 - 4));
    // Clear empty space on the left: the bubble starts past halfway.
    expect(tester.getTopLeft(box).dx, greaterThan(500));
  });

  testWidgets('short AI bubble is small and left-aligned at desktop',
      (tester) async {
    await pumpBubble(
      tester,
      MessageBubble(
        ChatMessage(text: 'Hello there', isUser: false),
        onReply: () {},
        onDelete: () {},
      ),
      size: const Size(1200, 900),
    );

    final box = bubbleBox(aiColor);
    expect(box, findsOneWidget);
    final width = tester.getSize(box).width;

    // The Markdown reply hugs its short text too — far below the cap.
    expect(width, lessThan(300));
    // Left edge just after the 12px padding — no avatar sits next to
    // the AI bubble any more.
    expect(tester.getTopLeft(box).dx, moreOrLessEquals(12));
    // Clear empty space on the right.
    expect(tester.getTopRight(box).dx, lessThan(800));
  });

  testWidgets('no avatar picture next to an AI reply', (tester) async {
    await pumpBubble(
      tester,
      MessageBubble(
        ChatMessage(text: 'Hello there', isUser: false),
        onReply: () {},
        onDelete: () {},
      ),
      size: const Size(1200, 900),
    );

    // The QYVERO logo stays in the app bar/sidebar, but no image
    // renders beside the message bubble itself.
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('short user bubble is narrower than a long AI bubble',
      (tester) async {
    await pumpBubble(
      tester,
      MessageBubble(
        ChatMessage(text: 'Hello', isUser: true),
        onReply: () {},
        onDelete: () {},
      ),
      size: const Size(1200, 900),
    );
    final userWidth = tester.getSize(bubbleBox(userColor)).width;

    await pumpBubble(
      tester,
      MessageBubble(
        ChatMessage(text: longText, isUser: false),
        onReply: () {},
        onDelete: () {},
      ),
      size: const Size(1200, 900),
    );
    final aiWidth = tester.getSize(bubbleBox(aiColor)).width;

    expect(userWidth, lessThan(aiWidth));
  });

  testWidgets('long message caps at 480px at desktop width', (tester) async {
    await pumpBubble(
      tester,
      MessageBubble(
        ChatMessage(text: longText, isUser: false),
        onReply: () {},
        onDelete: () {},
      ),
      size: const Size(1200, 900),
    );

    final box = bubbleBox(aiColor);
    expect(box, findsOneWidget);
    expect(tester.getSize(box).width, moreOrLessEquals(480));
    // Still left-aligned at the cap — no avatar offset any more.
    expect(tester.getTopLeft(box).dx, moreOrLessEquals(12));
  });

  testWidgets('long message caps at 85% of a narrow column', (tester) async {
    await pumpBubble(
      tester,
      MessageBubble(
        ChatMessage(text: longText, isUser: true),
        onReply: () {},
        onDelete: () {},
      ),
      size: const Size(500, 900),
    );

    final box = bubbleBox(userColor);
    expect(box, findsOneWidget);
    // 85% of the 500px column = 425, below the 480 cap.
    expect(tester.getSize(box).width, moreOrLessEquals(425));
    // Still right-aligned: right edge at the column's right edge
    // (minus the 12px padding and the 4px trailing spacer).
    expect(tester.getTopRight(box).dx, moreOrLessEquals(500 - 12 - 4));
  });

  testWidgets('phone width behaves like desktop: hug, right/left sides',
      (tester) async {
    // Short user bubble at phone width (360px).
    await pumpBubble(
      tester,
      MessageBubble(
        ChatMessage(text: 'Hello', isUser: true),
        onReply: () {},
        onDelete: () {},
      ),
      size: const Size(360, 900),
    );
    final userBox = bubbleBox(userColor);
    expect(userBox, findsOneWidget);
    final userWidth = tester.getSize(userBox).width;
    // Small bubble, far below the 306 cap (85% of 360).
    expect(userWidth, lessThan(200));
    // Right-aligned: right edge at the column's right edge (minus
    // the 12px padding and the 4px trailing spacer).
    expect(tester.getTopRight(userBox).dx, moreOrLessEquals(360 - 12 - 4));

    // Long AI bubble at phone width (360px).
    await pumpBubble(
      tester,
      MessageBubble(
        ChatMessage(text: longText, isUser: false),
        onReply: () {},
        onDelete: () {},
      ),
      size: const Size(360, 900),
    );
    final aiBox = bubbleBox(aiColor);
    expect(aiBox, findsOneWidget);
    // Caps at 85% of the 360px column = 306.
    expect(tester.getSize(aiBox).width, moreOrLessEquals(306));
    // Left-aligned: left edge just after the 12px padding — no
    // avatar any more.
    expect(tester.getTopLeft(aiBox).dx, moreOrLessEquals(12));

    // The short user bubble is narrower than the capped AI bubble.
    expect(userWidth, lessThan(tester.getSize(aiBox).width));
  });
}
