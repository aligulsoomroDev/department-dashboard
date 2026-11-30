import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';
import '../domain/mentorship_model.dart';

final mentorshipRepositoryProvider = Provider<MentorshipRepository>((ref) {
  return MentorshipRepository(SupabaseConfig.client);
});

class MentorshipRepository {
  final SupabaseClient _client;

  MentorshipRepository(this._client);

  Future<List<MentorshipModel>> fetchRequests() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    // Fetch requests where user is student or mentor
    final response = await _client
        .from('mentorship_requests')
        .select('*, student:student_id(full_name), mentor:mentor_id(full_name)')
        .or('student_id.eq.$userId,mentor_id.eq.$userId')
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((item) => MentorshipModel.fromMap(item))
        .toList();
  }

  Future<void> createRequest({
    required String mentorId,
    required String subject,
    required String message,
  }) async {
    final studentId = _client.auth.currentUser?.id;
    if (studentId == null) throw Exception('User not authenticated');

    await _client.from('mentorship_requests').insert({
      'student_id': studentId,
      'mentor_id': mentorId,
      'subject': subject,
      'message': message,
      'status': 'pending',
    });
  }

  Future<void> updateStatus(String requestId, String status) async {
    await _client
        .from('mentorship_requests')
        .update({'status': status, 'updated_at': DateTime.now().toIso8601String()})
        .eq('id', requestId);
  }
}
