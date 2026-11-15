// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tests_patrick/widgets/greeting_card.dart';

void main()
{
  group
  ('GreetingCard',()
    {
      testWidgets("Greeting text shows from render check",
        (WidgetTester tester) async
        {
          await tester.pumpWidget(
            const MaterialApp(
              home: Scaffold(
                body: GreetingCard(userName:"Alice"),
              ),
            ),
          );
          expect(find.text("Hello, Alice!"),findsOneWidget);
        }
      );

      testWidgets("Initial state shows likes as zero",
        (WidgetTester tester) async
        {
          await tester.pumpWidget(
            const MaterialApp(
              home: Scaffold(
                body: GreetingCard(userName:"Alice"),
              ),
            ),
          );
          expect(find.text("Likes: 0"),findsOneWidget);
        }
      );

      testWidgets("Tap like button increases the number of Likes.",
        (WidgetTester tester) async
        {
          await tester.pumpWidget(
            const MaterialApp(
              home: Scaffold(
                body: GreetingCard(userName:"Alice"),
              ),
            ),
          );
          await tester.tap(find.byKey(const Key("like_button_key")));
          await tester.pump();
          expect(find.text("Likes: 1"),findsOneWidget);
        }
      );
    }
  );
}