import 'package:flutter_test/flutter_test.dart';
import 'package:gymmate/repositories/auth_repository.dart';

void main() {
  group('MockAuthRepository Unit Tests', () {
    late MockAuthRepository authRepo;

    setUp(() {
      authRepo = MockAuthRepository();
    });

    test('Initial user is null', () {
      expect(authRepo.currentUser, isNull);
    });

    test('Login with correct default user returns UserModel', () async {
      final user = await authRepo.loginWithEmail("john.doe@gymmate.com", "password123");
      expect(user, isNotNull);
      expect(user!.email, "john.doe@gymmate.com");
      expect(user.name, "John Doe");
      expect(authRepo.currentUser, isNotNull);
    });

    test('Login with incorrect password throws exception', () async {
      expect(
        () => authRepo.loginWithEmail("john.doe@gymmate.com", "wrong_pass"),
        throwsA(isA<Exception>()),
      );
    });

    test('Registration creates user profile and allows login', () async {
      final user = await authRepo.registerWithEmail(
        "alice@gymmate.com",
        "password999",
        "Alice Cooper",
        "+1 (555) 777-7777",
      );
      expect(user, isNotNull);
      expect(user!.email, "alice@gymmate.com");
      expect(user.name, "Alice Cooper");
      expect(authRepo.currentUser!.email, "alice@gymmate.com");
    });
  });
}
