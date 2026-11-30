import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';
import '../../auth/domain/user_profile.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(SupabaseConfig.client);
});

class ProfileRepository {
  final SupabaseClient _client;
  static const String profileBucket = 'profile-images';

  ProfileRepository(this._client);

  Future<UserProfile> updateProfile({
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
    final response = await _client
        .from('profiles')
        .update({
          'full_name': fullName,
          'username': username,
          'bio': bio,
          'semester': semester,
          'batch': batch,
          'github_url': githubUrl,
          'linkedin_url': linkedinUrl,
          'portfolio_url': portfolioUrl,
          'profile_image': profileImage,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', userId)
        .select()
        .single();

    return UserProfile.fromMap(response);
  }

  Future<String> uploadProfileImage(String userId, Uint8List bytes, String fileName) async {
    final sanitized = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9_\-\.]'), '_');
    final path = 'profiles/$userId/${DateTime.now().millisecondsSinceEpoch}_$sanitized';

    await _client.storage.from(profileBucket).uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );

    return _client.storage.from(profileBucket).getPublicUrl(path);
  }

  Future<List<Map<String, dynamic>>> fetchSkills() async {
    final res = await _client.from('skills').select();
    return List<Map<String, dynamic>>.from(res);
  }

  Future<List<Map<String, dynamic>>> fetchUserSkills(String userId) async {
    final res = await _client
        .from('user_skills')
        .select('id, proficiency_level, skills(id, name, category)')
        .eq('user_id', userId);
    return List<Map<String, dynamic>>.from(res);
  }

  Future<void> addUserSkill(String userId, String skillName, String category) async {
    // 1. Ensure skill exists in skills table
    var skillRes = await _client
        .from('skills')
        .select('id')
        .ilike('name', skillName)
        .maybeSingle();

    String skillId;
    if (skillRes != null) {
      skillId = skillRes['id'] as String;
    } else {
      final ins = await _client
          .from('skills')
          .insert({'name': skillName, 'category': category})
          .select('id')
          .single();
      skillId = ins['id'] as String;
    }

    // 2. Link to user_skills
    await _client.from('user_skills').upsert({
      'user_id': userId,
      'skill_id': skillId,
      'proficiency_level': 'intermediate',
    }, onConflict: 'user_id,skill_id');
  }

  Future<void> removeUserSkill(String userSkillId) async {
    await _client.from('user_skills').delete().eq('id', userSkillId);
  }
}
