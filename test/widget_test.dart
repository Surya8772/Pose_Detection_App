import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:posedetectionapp/auth/login_page.dart';

void main() {
  testWidgets('Login page loads correctly', (WidgetTester tester) async {

    await tester.pumpWidget(
      const MaterialApp(
        home: LoginPage(),
      ),
    );

    await tester.pumpAndSettle();

    // Verify LOGIN title exists
    expect(find.text('LOGIN'), findsOneWidget);

    // Verify input fields exist
    expect(find.byType(TextField), findsNWidgets(2));

    // Verify Login button exists
    expect(find.text('Login'), findsOneWidget);

    // Verify Create Account button exists
    expect(find.text('Create Account'), findsOneWidget);
  });
}