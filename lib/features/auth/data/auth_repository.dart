import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/supabase_config.dart';
import '../domain/user_profile.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(SupabaseConfig.client);
});

class AuthRepository {
  final SupabaseClient _client;

  AuthRepository(this._client);

  Session? get currentSession => _client.auth.currentSession;
  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    required String department,
    required String role,
    int? semester,
    String? rollNumber,
  }) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        'department': department,
        'role': role,
        'semester': semester,
        'roll_number': rollNumber,
      },
    );
    return response;
  }

  Future<AuthResponse> verifyOTP({
    required String email,
    required String token,
  }) async {
    return await _client.auth.verifyOTP(
      email: email,
      token: token,
      type: OtpType.signup,
    );
  }

  Future<void> resendOTP({required String email}) async {
    await _client.auth.resend(email: email, type: OtpType.signup);
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<void> resetPassword({required String email}) async {
    await _client.auth.resetPasswordForEmail(email);
  }

  Future<UserProfile?> fetchUserProfile(String userId) async {
    try {
      final response = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      if (response != null) {
        return UserProfile.fromMap(response);
      }

      final user = currentUser;
      if (user != null && user.id == userId) {
        return await ensureUserProfile(user);
      }
      return null;
    } catch (e) {
      final user = currentUser;
      if (user != null && user.id == userId) {
        return await ensureUserProfile(user);
      }
      return null;
    }
  }

  Future<UserProfile?> ensureUserProfile(User user) async {
    final meta = user.userMetadata ?? {};
    final fullName =
        meta['full_name'] as String? ?? user.email?.split('@').first ?? 'User';
    final department =
        meta['department'] as String? ?? 'Software Engineering';
    final role = meta['role'] as String? ?? 'student';
    final semester = meta['semester'] is int
        ? meta['semester'] as int
        : (int.tryParse(meta['semester']?.toString() ?? '1'));
    final rollNumber = meta['roll_number'] as String?;

    try {
      final profileMap = {
        'id': user.id,
        'full_name': fullName,
        'email': user.email ?? '',
        'role': role,
        'department': department,
        'semester': semester,
        'roll_number': rollNumber,
        'account_status': 'active',
        'updated_at': DateTime.now().toIso8601String(),
      };

      final inserted = await _client
          .from('profiles')
          .upsert(profileMap)
          .select()
          .single();

      return UserProfile.fromMap(inserted);
    } catch (_) {
      return UserProfile(
        id: user.id,
        fullName: fullName,
        email: user.email ?? '',
        role: role,
        department: department,
        semester: semester,
        rollNumber: rollNumber,
        accountStatus: 'active',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }
  }

  Future<void> updateProfile(UserProfile profile) async {
    await _client
        .from('profiles')
        .update({
          'full_name': profile.fullName,
          'department': profile.department,
          'semester': profile.semester,
          'roll_number': profile.rollNumber,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', profile.id);
  }

  Future<List<UserProfile>> fetchAllProfiles() async {
    final response = await _client
        .from('profiles')
        .select()
        .order('created_at', ascending: false);
    return (response as List)
        .map((data) => UserProfile.fromMap(data))
        .toList();
  }

  Future<void> updateUserRoleAndStatus({
    required String userId,
    required String role,
    required String accountStatus,
  }) async {
    await _client
        .from('profiles')
        .update({
          'role': role,
          'account_status': accountStatus,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', userId);
  }
}
