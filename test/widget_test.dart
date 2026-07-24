import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelligent_mobile_based_reminder_system/screens/splash_screen.dart';

void main() {
  testWidgets('splash screen shows system title', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SplashScreen()),
    );

    expect(
      find.text('Intelligent Reminder'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.notifications_active_rounded), findsOneWidget);
  });
}
