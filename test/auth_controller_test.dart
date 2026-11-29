import 'package:flutter_test/flutter_test.dart';
import 'package:swe/features/auth/domain/user_profile.dart';
import 'package:swe/features/auth/presentation/auth_controller.dart';

void main() {
  group('AuthStateModel Tests', () {
    test('initial state values are correct', () {
      const state = AuthStateModel();
      expect(state.isLoading, false);
      expect(state.errorMessage, null);
      expect(state.profile, null);
      expect(state.isEmailVerificationRequired, false);
    });

    test('copyWith works correctly', () {
      final now = DateTime.now();
      final profile = UserProfile(
        id: '123',
        fullName: 'Jane Doe',
        email: 'jane@example.com',
        role: 'student',
        department: 'Software Engineering',
        semester: 4,
        rollNumber: 'SE-123',
        accountStatus: 'active',
        createdAt: now,
        updatedAt: now,
      );

      const state = AuthStateModel();
      final updatedState = state.copyWith(
        isLoading: true,
        errorMessage: 'Some error',
        profile: profile,
        isEmailVerificationRequired: true,
      );

      expect(updatedState.isLoading, true);
      expect(updatedState.errorMessage, 'Some error');
      expect(updatedState.profile, profile);
      expect(updatedState.isEmailVerificationRequired, true);
    });
  });
}
