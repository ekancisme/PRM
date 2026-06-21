import 'package:flutter_test/flutter_test.dart';
import 'package:gymmate/main.dart';

void main() {
  testWidgets('App initialization test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const GymMateApp());

    // Verify that GymMateApp is present in the widget tree.
    expect(find.byType(GymMateApp), findsOneWidget);

    // Let the splash screen timer complete to avoid pending timers error.
    await tester.pumpAndSettle(const Duration(seconds: 3));
  });
}
