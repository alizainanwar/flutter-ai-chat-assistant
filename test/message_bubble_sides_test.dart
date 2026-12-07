import 'package:flutter/material.dart';
import 'package:flutter_ai_chat_assistant/models/chat_message.dart';
import 'package:flutter_ai_chat_assistant/widgets/message_bubble.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

/// Desktop bubble sides: every bubble keeps the same width (580px max,
/// 80% of the chat column when narrower), the user bubble sits on the
/// RIGHT and the AI bubble on the LEFT, with empty space on the
/// opposite side so the sender is clear at a glance.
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

  testWidgets('user bubble is right-aligned at desktop width', (tester) async {
    await pumpBubble(
      tester,
      MessageBubble(
        ChatMessage(text: 'Hello', isUser: true),
        onReply: () {},
        onDelete: () {},
      ),
      size: const Size(1200, 900),
    );

    final box = bubbleBox(const Color(0xFF2563EB));
    expect(box, findsOneWidget);
    final topLeft = tester.getTopLeft(box);
    final topRight = tester.getTopRight(box);
    final width = tester.getSize(box).width;

    // Same fixed width as every other bubble, not the full column.
    expect(width, 580);
    // Right edge at the column's right edge (minus the 12px padding
    // and the 4px trailing spacer after a user bubble).
    expect(topRight.dx, moreOrLessEquals(1200 - 12 - 4));
    // Clear empty space on the left: the bubble starts past halfway.
    expect(topLeft.dx, greaterThan(500));
  });

  testWidgets('AI bubble is left-aligned at desktop width', (tester) async {
    await pumpBubble(
      tester,
      MessageBubble(
        ChatMessage(text: 'Hello there', isUser: false),
        onReply: () {},
        onDelete: () {},
      ),
      size: const Size(1200, 900),
    );

    final box = bubbleBox(const Color(0xFFF8FAFC));
    expect(box, findsOneWidget);
    final topLeft = tester.getTopLeft(box);
    final topRight = tester.getTopRight(box);
    final width = tester.getSize(box).width;

    expect(width, 580);
    // Left edge just after the 12px padding + 36px avatar + 10px gap.
    expect(topLeft.dx, moreOrLessEquals(12 + 36 + 10));
    // Clear empty space on the right.
    expect(topRight.dx, lessThan(800));
  });

  testWidgets('user and AI bubbles have the same width', (tester) async {
    await pumpBubble(
      tester,
      MessageBubble(
        ChatMessage(text: 'Hello', isUser: true),
        onReply: () {},
        onDelete: () {},
      ),
      size: const Size(1200, 900),
    );
    final userWidth = tester.getSize(bubbleBox(const Color(0xFF2563EB))).width;

    await pumpBubble(
      tester,
      MessageBubble(
        ChatMessage(text: 'Hello there', isUser: false),
        onReply: () {},
        onDelete: () {},
      ),
      size: const Size(1200, 900),
    );
    final aiWidth = tester.getSize(bubbleBox(const Color(0xFFF8FAFC))).width;

    expect(userWidth, aiWidth);
  });

  testWidgets('bubble width is capped at 80% of a narrow column', (
    tester,
  ) async {
    await pumpBubble(
      tester,
      MessageBubble(
        ChatMessage(text: 'Hello', isUser: true),
        onReply: () {},
        onDelete: () {},
      ),
      size: const Size(600, 900),
    );

    final box = bubbleBox(const Color(0xFF2563EB));
    expect(box, findsOneWidget);
    // 80% of the 600px column = 480, below the 580 cap.
    expect(tester.getSize(box).width, moreOrLessEquals(480));
    // Still right-aligned: right edge at the column's right edge
    // (minus the 12px padding and the 4px trailing spacer).
    expect(tester.getTopRight(box).dx, moreOrLessEquals(600 - 12 - 4));
  });

  testWidgets('phone width behaves like desktop: same sides, same width', (
    tester,
  ) async {
    // User bubble at phone width (360px).
    await pumpBubble(
      tester,
      MessageBubble(
        ChatMessage(text: 'Hello', isUser: true),
        onReply: () {},
        onDelete: () {},
      ),
      size: const Size(360, 900),
    );
    final userBox = bubbleBox(const Color(0xFF2563EB));
    expect(userBox, findsOneWidget);
    final userWidth = tester.getSize(userBox).width;
    // 80% of the 360px column = 288, below the 580 cap.
    expect(userWidth, moreOrLessEquals(288));
    // Right-aligned: right edge at the column's right edge (minus
    // the 12px padding and the 4px trailing spacer).
    expect(tester.getTopRight(userBox).dx, moreOrLessEquals(360 - 12 - 4));

    // AI bubble at phone width (360px).
    await pumpBubble(
      tester,
      MessageBubble(
        ChatMessage(text: 'Hello there', isUser: false),
        onReply: () {},
        onDelete: () {},
      ),
      size: const Size(360, 900),
    );
    final aiBox = bubbleBox(const Color(0xFFF8FAFC));
    expect(aiBox, findsOneWidget);
    final aiWidth = tester.getSize(aiBox).width;
    expect(aiWidth, moreOrLessEquals(288));
    // Left-aligned: left edge just after the 12px padding + 36px
    // avatar + 10px gap.
    expect(tester.getTopLeft(aiBox).dx, moreOrLessEquals(12 + 36 + 10));

    // Same width on the phone, like on desktop.
    expect(userWidth, aiWidth);
  });
}
