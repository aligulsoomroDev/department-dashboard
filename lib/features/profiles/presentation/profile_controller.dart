import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failures.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/profile_repository.dart';

final profileControllerProvider =
    StateNotifierProvider<ProfileController, ProfileState>((ref) {
      return ProfileController(ref.watch(profileRepositoryProvider), ref);
    });

class ProfileState {
  final bool isLoading;
  final String? errorMessage;
  final String? successMessage;
  final List<Map<String, dynamic>> userSkills;
  final List<Map<String, dynamic>> allSkills;

  const ProfileState({
    this.isLoading = false,
    this.errorMessage,
    this.successMessage,
    this.userSkills = const [],
    this.allSkills = const [],
  });

  ProfileState copyWith({
    bool? isLoading,
    String? errorMessage,
    String? successMessage,
    List<Map<String, dynamic>>? userSkills,
    List<Map<String, dynamic>>? allSkills,
  }) {
    return ProfileState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      successMessage: successMessage,
      userSkills: userSkills ?? this.userSkills,
      allSkills: allSkills ?? this.allSkills,
    );
  }
}

class ProfileController extends StateNotifier<ProfileState> {
  final ProfileRepository _repository;
  final Ref _ref;

  ProfileController(this._repository, this._ref) : super(const ProfileState());

  Future<void> loadUserData(String userId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final userSkills = await _repository.fetchUserSkills(userId);
      final allSkills = await _repository.fetchSkills();
      state = state.copyWith(
        isLoading: false,
        userSkills: userSkills,
        allSkills: allSkills,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppErrorFormatter.format(e),
      );
    }
  }

  Future<bool> updateProfile({
    required String userId,
    required String fullName,
    required String? username,
    required String? bio,
    required int? semester,
    required String? batch,
    required String? githubUrl,
    required String? linkedinUrl,
    required String? portfolioUrl,
    required String? profileImage,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final updatedProfile = await _repository.updateProfile(
        userId: userId,
        fullName: fullName,
        username: username,
        bio: bio,
        semester: semester,
        batch: batch,
        githubUrl: githubUrl,
        linkedinUrl: linkedinUrl,
        portfolioUrl: portfolioUrl,
        profileImage: profileImage,
      );

      // Update auth controller profile state
      await _ref.read(authControllerProvider.notifier).loadUserProfile(userId);

      state = state.copyWith(
        isLoading: false,
        successMessage: 'Profile updated successfully!',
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

  Future<String?> uploadImage(String userId, Uint8List bytes, String fileName) async {
    try {
      return await _repository.uploadProfileImage(userId, bytes, fileName);
    } catch (e) {
      state = state.copyWith(errorMessage: AppErrorFormatter.format(e));
      return null;
    }
  }

  Future<void> addSkill(String userId, String skillName, String category) async {
    try {
      await _repository.addUserSkill(userId, skillName, category);
      await loadUserData(userId);
      state = state.copyWith(successMessage: 'Skill added successfully!');
    } catch (e) {
      state = state.copyWith(errorMessage: AppErrorFormatter.format(e));
    }
  }

  Future<void> removeSkill(String userId, String userSkillId) async {
    try {
      await _repository.removeUserSkill(userSkillId);
      await loadUserData(userId);
      state = state.copyWith(successMessage: 'Skill removed.');
    } catch (e) {
      state = state.copyWith(errorMessage: AppErrorFormatter.format(e));
    }
  }
}
