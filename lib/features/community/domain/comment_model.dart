class CommentModel {
  final String id;
  final String postId;
  final String authorId;
  final String authorName;
  final String? authorImage;
  final String content;
  final DateTime createdAt;

  const CommentModel({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.authorName,
    this.authorImage,
    required this.content,
    required this.createdAt,
  });

  factory CommentModel.fromMap(Map<String, dynamic> map) {
    final profileRaw = map['profiles'];
    Map<String, dynamic>? profile;
    if (profileRaw is Map<String, dynamic>) {
      profile = profileRaw;
    } else if (profileRaw is List && profileRaw.isNotEmpty) {
      profile = profileRaw.first as Map<String, dynamic>?;
    }

    final name = profile?['full_name']?.toString();

    return CommentModel(
      id: map['id']?.toString() ?? '',
      postId: map['post_id']?.toString() ?? '',
      authorId: map['author_id']?.toString() ?? '',
      authorName: (name == null || name.trim().isEmpty)
          ? 'Department Member'
          : name,
      authorImage: profile?['profile_image']?.toString(),
      content: map['content']?.toString() ?? '',
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
