import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';
import '../domain/project_model.dart';

final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  return ProjectRepository(SupabaseConfig.client);
});

class ProjectRepository {
  final SupabaseClient _client;

  ProjectRepository(this._client);

  Future<List<ProjectModel>> fetchProjects() async {
    final response = await _client
        .from('projects')
        .select('*, profiles:creator_id(full_name, role)')
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((item) => ProjectModel.fromMap(item))
        .toList();
  }

  Future<void> createProject({
    required String title,
    required String description,
    required String objectives,
    required List<String> technologies,
    required int teamSize,
    required String category,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    await _client.from('projects').insert({
      'creator_id': userId,
      'title': title,
      'description': description,
      'objectives': objectives,
      'technologies': technologies,
      'team_size': teamSize,
      'project_category': category,
      'status': 'recruiting',
    });
  }

  Future<void> applyToProject(String projectId, String message) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    await _client.from('project_applications').insert({
      'project_id': projectId,
      'student_id': userId,
      'message': message,
      'status': 'pending',
    });
  }
}
