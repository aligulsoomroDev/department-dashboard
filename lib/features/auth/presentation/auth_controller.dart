import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failures.dart';
import '../data/auth_repository.dart';
import '../domain/user_profile.dart';

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthStateModel>((ref) {
      return AuthController(ref.watch(authRepositoryProvider));
    });

class AuthStateModel {
  final bool isLoading;
  final String? errorMessage;
  final UserProfile? profile;
  final bool isEmailVerificationRequired;

  const AuthStateModel({
    this.isLoading = false,
    this.errorMessage,
    this.profile,
    this.isEmailVerificationRequired = false,
  });

  AuthStateModel copyWith({
    bool? isLoading,
    String? errorMessage,
    UserProfile? profile,
    bool? isEmailVerificationRequired,
  }) {
    return AuthStateModel(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      profile: profile ?? this.profile,
      isEmailVerificationRequired:
          isEmailVerificationRequired ?? this.isEmailVerificationRequired,
    );
  }
}

class AuthController extends StateNotifier<AuthStateModel> {
  final AuthRepository _authRepository;

  AuthController(this._authRepository) : super(const AuthStateModel()) {
    _init();
  }

  void clearError() {
    if (state.errorMessage != null) {
      state = state.copyWith(errorMessage: null);
    }
  }

  Future<void> _init() async {
    final user = _authRepository.currentUser;
    if (user != null) {
      await loadUserProfile(user.id, quietOnFail: true);
    }
  }

  Future<void> loadUserProfile(
    String userId, {
    bool quietOnFail = false,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final profile = await _authRepository.fetchUserProfile(userId);
      if (profile != null) {
        if (profile.accountStatus == 'suspended') {
          state = state.copyWith(
            isLoading: false,
            errorMessage:
                'Your account has been suspended. Please contact administration.',
          );
          await _authRepository.signOut();
          return;
        }
        state = state.copyWith(isLoading: false, profile: profile);
      } else {
        if (!quietOnFail) {
          await _authRepository.signOut();
        }
        state = state.copyWith(
          isLoading: false,
          errorMessage:
              quietOnFail
                  ? null
                  : 'Could not load user profile. Please sign in.',
        );
      }
    } catch (e) {
      if (!quietOnFail) {
        await _authRepository.signOut();
      }
      state = state.copyWith(
        isLoading: false,
        errorMessage: quietOnFail ? null : AppErrorFormatter.format(e),
      );
    }
  }

  Future<bool> signIn({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final response = await _authRepository.signIn(
        email: email,
        password: password,
      );
      final user = response.user;
      if (user != null) {
        await loadUserProfile(user.id);
        return state.errorMessage == null && state.profile != null;
      }
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Login failed. Please check your credentials.',
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppErrorFormatter.format(e),
      );
      return false;
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
    required String department,
    required String role,
    int? semester,
    String? rollNumber,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final response = await _authRepository.signUp(
        email: email,
        password: password,
        fullName: fullName,
        department: department,
        role: role,
        semester: semester,
        rollNumber: rollNumber,
      );

      final user = response.user;
      if (user == null) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Registration failed. Please try again.',
        );
        return false;
      }

      final bool isEmailConfirmed = user.emailConfirmedAt != null;
      final bool hasSession = response.session != null;
      final bool isVerificationRequired = !hasSession || !isEmailConfirmed;

      if (!isVerificationRequired) {
        await loadUserProfile(user.id);
      }

      state = state.copyWith(
        isLoading: false,
        errorMessage: null,
        isEmailVerificationRequired: isVerificationRequired,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppErrorFormatter.format(e),
      );
      return false;
    }
  }

  Future<bool> verifyOTP({required String email, required String token}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final response = await _authRepository.verifyOTP(
        email: email,
        token: token,
      );
      final user = response.user;
      if (user != null) {
        await loadUserProfile(user.id);
        return state.errorMessage == null && state.profile != null;
      }
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Invalid OTP verification code.',
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppErrorFormatter.format(e),
      );
      return false;
    }
  }

  Future<bool> resendOTP({required String email}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _authRepository.resendOTP(email: email);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppErrorFormatter.format(e),
      );
      return false;
    }
  }

  Future<void> signOut() async {
    state = state.copyWith(isLoading: true);
    await _authRepository.signOut();
    state = const AuthStateModel();
  }

  Future<bool> resetPassword({required String email}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _authRepository.resetPassword(email: email);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppErrorFormatter.format(e),
      );
      return false;
    }
  }
}
