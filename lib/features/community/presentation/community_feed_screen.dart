import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/responsive_scaffold.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../auth/presentation/auth_controller.dart';
import '../presentation/community_controller.dart';
import '../domain/comment_model.dart';

class CommunityFeedScreen extends ConsumerStatefulWidget {
  const CommunityFeedScreen({super.key});

  @override
  ConsumerState<CommunityFeedScreen> createState() => _CommunityFeedScreenState();
}

class _CommunityFeedScreenState extends ConsumerState<CommunityFeedScreen> {
  final _postController = TextEditingController();
  String _selectedCategory = 'general';

  @override
  void dispose() {
    _postController.dispose();
    super.dispose();
  }

  void _submitPost() async {
    if (_postController.text.trim().isEmpty) return;
    final success = await ref
        .read(communityControllerProvider.notifier)
        .createPost(
          content: _postController.text.trim(),
          category: _selectedCategory,
        );
    if (success) {
      _postController.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Post published successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }

  void _showCommentsSheet(BuildContext context, String postId) {
    final commentController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: SizedBox(
          height: MediaQuery.of(sheetContext).size.height * 0.6,
          child: Column(
            children: [
              const Text(
                'Post Comments',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryNavy,
                ),
              ),
              const Divider(),
              Expanded(
                child: FutureBuilder<List<CommentModel>>(
                  future: ref
                      .read(communityControllerProvider.notifier)
                      .fetchComments(postId),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final comments = snapshot.data ?? [];
                    if (comments.isEmpty) {
                      return const Center(
                        child: Text(
                          'No comments yet. Be the first to reply!',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      );
                    }
                    return ListView.builder(
                      itemCount: comments.length,
                      itemBuilder: (context, index) {
                        final comment = comments[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primaryNavy,
                            child: Text(
                              comment.authorName.isNotEmpty
                                  ? comment.authorName[0].toUpperCase()
                                  : 'U',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(
                            comment.authorName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(comment.content),
                        );
                      },
                    );
                  },
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: commentController,
                      decoration: const InputDecoration(
                        hintText: 'Write a comment...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.send, color: AppColors.secondaryTeal),
                    onPressed: () async {
                      if (commentController.text.trim().isEmpty) return;
                      await ref
                          .read(communityControllerProvider.notifier)
                          .addComment(postId, commentController.text.trim());
                      commentController.clear();
                      setState(() {});
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(communityControllerProvider);
    final authState = ref.watch(authControllerProvider);
    final profile = authState.profile;

    return ResponsiveScaffold(
      title: 'Student Community',
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(communityControllerProvider.notifier).loadPosts();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Create Post Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.cardBorder),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppColors.primaryNavy,
                          child: Text(
                            profile?.fullName.isNotEmpty == true
                                ? profile!.fullName[0].toUpperCase()
                                : 'U',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _postController,
                            maxLines: 3,
                            minLines: 1,
                            decoration: const InputDecoration(
                              hintText:
                                  'Share thoughts, code snippets, or questions...',
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        DropdownButton<String>(
                          value: _selectedCategory,
                          underline: const SizedBox(),
                          items: const [
                            DropdownMenuItem(
                              value: 'general',
                              child: Text('💬 General'),
                            ),
                            DropdownMenuItem(
                              value: 'project',
                              child: Text('🚀 Project'),
                            ),
                            DropdownMenuItem(
                              value: 'help',
                              child: Text('❓ Question'),
                            ),
                            DropdownMenuItem(
                              value: 'career',
                              child: Text('💼 Career'),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedCategory = val);
                            }
                          },
                        ),
                        ElevatedButton(
                          onPressed: state.isLoading ? null : _submitPost,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryNavy,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Post'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Posts Feed
            state.isLoading && state.posts.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: CircularProgressIndicator(),
                    ),
                  )
                : state.posts.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.forum_outlined,
                    title: 'No Community Posts Yet',
                    message:
                        'Be the first department member to start a discussion!',
                    onAction: () {},
                    actionLabel: 'Refresh',
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.posts.length,
                    itemBuilder: (context, index) {
                      final post = state.posts[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(color: AppColors.cardBorder),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: AppColors.secondaryTeal,
                                    backgroundImage: post.authorImage != null
                                        ? NetworkImage(post.authorImage!)
                                        : null,
                                    child: post.authorImage == null
                                        ? Text(
                                            post.authorName.isNotEmpty
                                                ? post.authorName[0].toUpperCase()
                                                : 'U',
                                            style: const TextStyle(
                                              color: Colors.white,
                                            ),
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          post.authorName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          '${post.authorRole.toUpperCase()} • ${post.category.toUpperCase()}',
                                          style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      post.isSaved
                                          ? Icons.bookmark
                                          : Icons.bookmark_border,
                                      color: post.isSaved
                                          ? AppColors.secondaryTeal
                                          : AppColors.textSecondary,
                                    ),
                                    onPressed: () => ref
                                        .read(
                                          communityControllerProvider.notifier,
                                        )
                                        .toggleSave(post.id, post.isSaved),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                post.content,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textPrimary,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 16),
                              const Divider(height: 1),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  TextButton.icon(
                                    icon: Icon(
                                      post.isLiked
                                          ? Icons.thumb_up
                                          : Icons.thumb_up_outlined,
                                      color: post.isLiked
                                          ? AppColors.secondaryTeal
                                          : AppColors.textSecondary,
                                      size: 18,
                                    ),
                                    label: Text(
                                      '${post.likesCount}',
                                      style: TextStyle(
                                        color: post.isLiked
                                            ? AppColors.secondaryTeal
                                            : AppColors.textSecondary,
                                      ),
                                    ),
                                    onPressed: () => ref
                                        .read(
                                          communityControllerProvider.notifier,
                                        )
                                        .toggleLike(post.id, post.isLiked),
                                  ),
                                  TextButton.icon(
                                    icon: const Icon(
                                      Icons.chat_bubble_outline,
                                      size: 18,
                                      color: AppColors.textSecondary,
                                    ),
                                    label: Text(
                                      '${post.commentsCount}',
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    onPressed: () =>
                                        _showCommentsSheet(context, post.id),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
