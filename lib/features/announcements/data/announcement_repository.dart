import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/supabase_config.dart';
import '../domain/announcement_model.dart';

final announcementRepositoryProvider = Provider<AnnouncementRepository>((ref) {
  return AnnouncementRepository(SupabaseConfig.client);
});

class AnnouncementRepository {
  final SupabaseClient _client;

  AnnouncementRepository(this._client);

  Future<List<AnnouncementModel>> fetchAnnouncements() async {
    final response = await _client
        .from('announcements')
        .select('*, profiles:author_id(full_name, role, profile_image)')
        .order('published_at', ascending: false);

    return (response as List)
        .map((item) => AnnouncementModel.fromMap(item))
        .toList();
  }

  Future<void> createAnnouncement({
    required String title,
    required String body,
    required String audience,
    String? classId,
    String? subjectId,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    await _client.from('announcements').insert({
      'title': title,
      'body': body,
      'author_id': userId,
      'audience': audience,
      'class_id': classId,
      'subject_id': subjectId,
    });
  }

  Future<void> deleteAnnouncement(String announcementId) async {
    await _client.from('announcements').delete().eq('id', announcementId);
  }
}
