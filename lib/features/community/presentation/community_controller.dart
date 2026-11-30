import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failures.dart';
import '../data/community_repository.dart';
import '../domain/post_model.dart';
import '../domain/comment_model.dart';

final communityControllerProvider =
    StateNotifierProvider<CommunityController, CommunityState>((ref) {
      return CommunityController(ref.watch(communityRepositoryProvider));
    });

class CommunityState {
  final bool isLoading;
  final List<PostModel> posts;
  final String? errorMessage;
  final String? successMessage;

  const CommunityState({
    this.isLoading = false,
    this.posts = const [],
    this.errorMessage,
    this.successMessage,
  });

  CommunityState copyWith({
    bool? isLoading,
    List<PostModel>? posts,
    String? errorMessage,
    String? successMessage,
  }) {
    return CommunityState(
      isLoading: isLoading ?? this.isLoading,
      posts: posts ?? this.posts,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }
}

class CommunityController extends StateNotifier<CommunityState> {
  final CommunityRepository _repository;

  CommunityController(this._repository) : super(const CommunityState()) {
    loadPosts();
  }

  Future<void> loadPosts() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final posts = await _repository.fetchPosts();
      state = state.copyWith(isLoading: false, posts: posts);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppErrorFormatter.format(e),
      );
    }
  }

  Future<bool> createPost({
    required String content,
    String category = 'general',
    String visibility = 'public',
    List<String> mediaUrls = const [],
  }) async {
    if (content.trim().isEmpty) {
      state = state.copyWith(errorMessage: 'Post content cannot be empty.');
      return false;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _repository.createPost(
        content: content,
        category: category,
        visibility: visibility,
        mediaUrls: mediaUrls,
      );
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Post published successfully.',
      );
      await loadPosts();
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppErrorFormatter.format(e),
      );
      return false;
    }
  }

  Future<void> toggleLike(String postId, bool currentIsLiked) async {
    try {
      await _repository.toggleLike(postId, currentIsLiked);
      state = state.copyWith(
        posts: state.posts.map((post) {
          if (post.id == postId) {
            return post.copyWith(
              isLiked: !currentIsLiked,
              likesCount: currentIsLiked ? post.likesCount - 1 : post.likesCount + 1,
            );
          }
          return post;
        }).toList(),
      );
    } catch (e) {
      state = state.copyWith(errorMessage: AppErrorFormatter.format(e));
    }
  }

  Future<void> toggleSave(String postId, bool currentIsSaved) async {
    try {
      await _repository.toggleSave(postId, currentIsSaved);
      state = state.copyWith(
        posts: state.posts.map((post) {
          if (post.id == postId) {
            return post.copyWith(isSaved: !currentIsSaved);
          }
          return post;
        }).toList(),
      );
    } catch (e) {
      state = state.copyWith(errorMessage: AppErrorFormatter.format(e));
    }
  }

  Future<List<CommentModel>> fetchComments(String postId) async {
    return await _repository.fetchComments(postId);
  }

  Future<void> addComment(String postId, String content) async {
    try {
      await _repository.addComment(postId, content);
      state = state.copyWith(
        posts: state.posts.map((post) {
          if (post.id == postId) {
            return post.copyWith(commentsCount: post.commentsCount + 1);
          }
          return post;
        }).toList(),
      );
    } catch (e) {
      state = state.copyWith(errorMessage: AppErrorFormatter.format(e));
    }
  }

  Future<void> deletePost(String postId) async {
    try {
      await _repository.deletePost(postId);
      state = state.copyWith(
        posts: state.posts.where((p) => p.id != postId).toList(),
        successMessage: 'Post deleted.',
      );
    } catch (e) {
      state = state.copyWith(errorMessage: AppErrorFormatter.format(e));
    }
  }
}
