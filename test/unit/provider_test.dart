import 'package:flutter_test/flutter_test.dart';
import 'package:gymmate/providers/progress_provider.dart';

void main() {
  group('ProgressProvider Unit Tests', () {
    late ProgressProvider progressProvider;

    setUp(() {
      progressProvider = ProgressProvider();
    });

    test('Initial State Metrics Verification', () {
      expect(progressProvider.currentWeight, 78.5);
      expect(progressProvider.currentBmi, 23.4);
      expect(progressProvider.currentBodyFat, 16.2);
      expect(progressProvider.bmiRange, "Normal Range");
      expect(progressProvider.consecutiveDaysHitGoal, 12);
    });

    test('Add Progress Log recalculates stats and updates streak', () async {
      // Setup mock user
      final success = await progressProvider.addProgressLog(
        userId: "test_user_id",
        weight: 75.0,
        bmi: 22.4,
        bodyFat: 15.5,
        notes: "Logging workout session progress",
      );

      expect(success, true);
      expect(progressProvider.currentWeight, 75.0);
      expect(progressProvider.currentBmi, 22.4);
      expect(progressProvider.currentBodyFat, 15.5);
      expect(progressProvider.consecutiveDaysHitGoal, 13); // Streak incremented
    });
  });
}
