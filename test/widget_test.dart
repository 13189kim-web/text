import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:regexpen/app.dart';

void main() {
  testWidgets('App starts without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: RegexPenApp(),
      ),
    );

    // Verify app title is shown
    expect(find.text('RegexPen'), findsOneWidget);
  });
}
