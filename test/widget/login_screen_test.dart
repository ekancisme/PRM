import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:gymmate/providers/auth_provider.dart';
import 'package:gymmate/ui/auth/login_screen.dart';

void main() {
  Widget createTestWidget() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const MaterialApp(
        home: LoginScreen(),
      ),
    );
  }

  testWidgets('LoginScreen initial layout validation', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());

    // Verify components render
    expect(find.text("Welcome Back"), findsOneWidget);
    expect(find.text("Email Address"), findsOneWidget);
    expect(find.text("Password"), findsOneWidget);
    expect(find.text("Sign In"), findsOneWidget);
    expect(find.text("Sign in with Google"), findsOneWidget);
  });

  testWidgets('LoginScreen validator triggers on empty inputs', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());

    // Tap Login Button
    await tester.tap(find.text("Sign In"));
    await tester.pump();

    // Verify validation errors are shown
    expect(find.text("Please enter your email"), findsOneWidget);
    expect(find.text("Please enter your password"), findsOneWidget);
  });

  testWidgets('LoginScreen invalid email formatting validator', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());

    // Enter bad email
    await tester.enterText(find.byType(TextFormField).first, "bademail");
    await tester.tap(find.text("Sign In"));
    await tester.pump();

    // Verify email formatting validation message
    expect(find.text("Please enter a valid email address"), findsOneWidget);
  });
}
