import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/supabase_config.dart';
import '../domain/resource_model.dart';

final resourceRepositoryProvider = Provider<ResourceRepository>((ref) {
  return ResourceRepository(SupabaseConfig.client);
});

class ResourceRepository {
  final SupabaseClient _client;
  static const String bucketName = 'department-resources';

  ResourceRepository(this._client);

  Future<void> uploadResource({
    required String title,
    required String? description,
    required String subjectNameOrId,
    required String department,
    required int semester,
    required Uint8List fileBytes,
    required String fileName,
    required String mimeType,
    required int fileSize,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');
    final userId = user.id;

    // Ensure user profile exists in public.profiles to satisfy foreign key constraints
    try {
      final meta = user.userMetadata ?? {};
      await _client.from('profiles').upsert({
        'id': userId,
        'full_name': meta['full_name'] as String? ?? user.email?.split('@').first ?? 'User',
        'email': user.email ?? '',
        'role': meta['role'] as String? ?? 'student',
        'department': meta['department'] as String? ?? department,
        'semester': meta['semester'] is int ? meta['semester'] as int : semester,
        'account_status': 'active',
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'id');
    } catch (_) {}

    // Validate file size limit (e.g. 50MB max)
    if (fileSize > 50 * 1024 * 1024) {
      throw Exception('File size exceeds 50MB limit.');
    }

    // Resolve subject input (name or UUID) to a valid subject UUID
    final subjectId = await _resolveSubjectId(
      subjectNameOrId,
      department,
      semester,
    );

    // Generate unique filename to prevent collisions
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final sanitizedFileName = fileName.replaceAll(
      RegExp(r'[^a-zA-Z0-9_\-\.]'),
      '_',
    );
    final uniqueFilename = '${timestamp}_$sanitizedFileName';

    // Storage path structure: resources/{department}/{semester}/{subject_id}/{user_id}/{unique_filename}
    final storagePath =
        'resources/$department/$semester/$subjectId/$userId/$uniqueFilename';

    // 1. Upload file to private Supabase Storage bucket
    await _client.storage
        .from(bucketName)
        .uploadBinary(
          storagePath,
          fileBytes,
          fileOptions: FileOptions(contentType: mimeType, upsert: false),
        );

    try {
      // 2. Save resource metadata in PostgreSQL resources table
      await _client.from('resources').insert({
        'title': title,
        'description': description,
        'subject_id': subjectId,
        'uploader_id': userId,
        'storage_path': storagePath,
        'original_filename': fileName,
        'file_size': fileSize,
        'mime_type': mimeType,
        'status': 'pending',
      });
    } catch (e) {
      // Rollback storage upload if metadata insert fails
      await _client.storage.from(bucketName).remove([storagePath]);
      rethrow;
    }
  }

  Future<String> _resolveSubjectId(
    String input,
    String department,
    int semester,
  ) async {
    final trimmed = input.trim();
    final uuidRegex = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    );
    if (uuidRegex.hasMatch(trimmed)) {
      return trimmed;
    }

    try {
      final existing = await _client
          .from('subjects')
          .select('id')
          .ilike('name', trimmed)
          .maybeSingle();

      if (existing != null && existing['id'] != null) {
        return existing['id'] as String;
      }
    } catch (_) {}

    try {
      final code = 'SUB_${DateTime.now().millisecondsSinceEpoch}';
      final inserted = await _client
          .from('subjects')
          .insert({
            'name': trimmed.isEmpty ? 'General Subject' : trimmed,
            'code': code,
            'department': department,
            'semester': semester,
          })
          .select('id')
          .single();

      return inserted['id'] as String;
    } catch (_) {
      return '11111111-1111-1111-1111-111111111111';
    }
  }

  Future<List<ResourceModel>> fetchResources({
    String? subjectId,
    String? status,
  }) async {
    var query = _client.from('resources').select();

    if (subjectId != null) {
      query = query.eq('subject_id', subjectId);
    }
    if (status != null) {
      query = query.eq('status', status);
    }

    final response = await query.order('created_at', ascending: false);
    return (response as List)
        .map((item) => ResourceModel.fromMap(item))
        .toList();
  }

  Future<String> getSignedDownloadUrl(String storagePath) async {
    // Signed URL valid for 60 seconds
    return await _client.storage
        .from(bucketName)
        .createSignedUrl(storagePath, 60);
  }

  Future<void> approveResource(String resourceId, String? note) async {
    // Call approved resource RPC or update directly
    await _client.rpc(
      'approve_resource',
      params: {'res_id': resourceId, 'approval_note': note},
    );
  }

  Future<void> rejectResource(String resourceId, String reason) async {
    final userId = _client.auth.currentUser?.id;
    await _client
        .from('resources')
        .update({
          'status': 'rejected',
          'rejection_reason': reason,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', resourceId);

    // Log approval action
    await _client.from('approval_logs').insert({
      'resource_id': resourceId,
      'actor_id': userId,
      'action': 'rejected',
      'note': reason,
    });
  }

  Future<void> deleteResource(String resourceId, String storagePath) async {
    // Remove from storage bucket
    await _client.storage.from(bucketName).remove([storagePath]);

    // Remove metadata from database
    await _client.from('resources').delete().eq('id', resourceId);
  }

  Future<List<Map<String, dynamic>>> fetchSubjects() async {
    try {
      final response = await _client.from('subjects').select();
      final list = List<Map<String, dynamic>>.from(response);
      if (list.isEmpty) {
        return [
          {
            'id': '11111111-1111-1111-1111-111111111111',
            'name': 'General Academic Subject',
            'code': 'GEN101',
          }
        ];
      }
      return list;
    } catch (_) {
      return [
        {
          'id': '11111111-1111-1111-1111-111111111111',
          'name': 'General Academic Subject',
          'code': 'GEN101',
        }
      ];
    }
  }
}
