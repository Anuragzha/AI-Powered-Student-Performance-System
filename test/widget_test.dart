// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:neurograde_ai/main.dart';

void main() {
  testWidgets('App shows splash screen and navigates to role selection',
      (WidgetTester tester) async {
    // Build the app and trigger a frame.
    await tester.pumpWidget(const NeuroGradeAI());

    // Verify the splash screen is displayed.
    expect(find.text('NeuroGrade AI'), findsOneWidget);
    expect(find.text('AI Powered Student Performance System'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Advance time to allow the splash timer to complete and navigate.
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    // Verify navigation to the next screen.
    expect(find.text('Select Your Role'), findsOneWidget);
  });
}
