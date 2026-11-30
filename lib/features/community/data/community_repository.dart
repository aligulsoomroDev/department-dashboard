import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';
import '../domain/post_model.dart';
import '../domain/comment_model.dart';

final communityRepositoryProvider = Provider<CommunityRepository>((ref) {
  return CommunityRepository(SupabaseConfig.client);
});

class CommunityRepository {
  final SupabaseClient _client;

  CommunityRepository(this._client);

  Future<List<PostModel>> fetchPosts() async {
    final userId = _client.auth.currentUser?.id;

    final response = await _client
        .from('posts')
        .select('*, profiles:author_id(full_name, role, profile_image)')
        .order('created_at', ascending: false);

    final List<dynamic> postsData = response as List<dynamic>;
    List<PostModel> posts = [];

    for (final item in postsData) {
      final postId = item['id'] as String;

      // Fetch likes count and user like status
      final likesRes = await _client
          .from('post_likes')
          .select('user_id')
          .eq('post_id', postId);
      final likesList = likesRes as List<dynamic>;
      final likesCount = likesList.length;
      final isLiked = userId != null && likesList.any((l) => l['user_id'] == userId);

      // Fetch comments count
      final commentsRes = await _client
          .from('post_comments')
          .select('id')
          .eq('post_id', postId);
      final commentsCount = (commentsRes as List<dynamic>).length;

      // Fetch saved status
      bool isSaved = false;
      if (userId != null) {
        final savedRes = await _client
            .from('saved_posts')
            .select('id')
            .eq('post_id', postId)
            .eq('user_id', userId)
            .maybeSingle();
        isSaved = savedRes != null;
      }

      // Fetch media
      final mediaRes = await _client
          .from('post_media')
          .select('file_url')
          .eq('post_id', postId);
      final mediaUrls = (mediaRes as List<dynamic>)
          .map((m) => m['file_url'] as String)
          .toList();

      posts.add(
        PostModel.fromMap(
          item,
          currentUserId: userId ?? '',
          likesCount: likesCount,
          commentsCount: commentsCount,
          isLiked: isLiked,
          isSaved: isSaved,
          mediaUrls: mediaUrls,
        ),
      );
    }

    return posts;
  }

  Future<void> createPost({
    required String content,
    String category = 'general',
    String visibility = 'public',
    List<String> mediaUrls = const [],
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    final postRes = await _client
        .from('posts')
        .insert({
          'author_id': userId,
          'content': content,
          'category': category,
          'visibility': visibility,
        })
        .select('id')
        .single();

    final postId = postRes['id'] as String;

    for (final url in mediaUrls) {
      await _client.from('post_media').insert({
        'post_id': postId,
        'file_url': url,
        'media_type': 'image',
      });
    }
  }

  Future<void> toggleLike(String postId, bool isLiked) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    if (isLiked) {
      await _client
          .from('post_likes')
          .delete()
          .eq('post_id', postId)
          .eq('user_id', userId);
    } else {
      await _client.from('post_likes').insert({
        'post_id': postId,
        'user_id': userId,
      });
    }
  }

  Future<void> toggleSave(String postId, bool isSaved) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    if (isSaved) {
      await _client
          .from('saved_posts')
          .delete()
          .eq('post_id', postId)
          .eq('user_id', userId);
    } else {
      await _client.from('saved_posts').insert({
        'post_id': postId,
        'user_id': userId,
      });
    }
  }

  Future<List<CommentModel>> fetchComments(String postId) async {
    final response = await _client
        .from('post_comments')
        .select('*, profiles:author_id(full_name, role, profile_image)')
        .eq('post_id', postId)
        .order('created_at', ascending: true);

    return (response as List<dynamic>)
        .map((item) => CommentModel.fromMap(item))
        .toList();
  }

  Future<void> addComment(String postId, String content) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    await _client.from('post_comments').insert({
      'post_id': postId,
      'author_id': userId,
      'content': content,
    });
  }

  Future<void> deletePost(String postId) async {
    await _client.from('posts').delete().eq('id', postId);
  }
}
