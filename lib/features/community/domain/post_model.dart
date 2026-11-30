class PostModel {
  final String id;
  final String authorId;
  final String authorName;
  final String authorRole;
  final String? authorImage;
  final String content;
  final String category;
  final String visibility;
  final DateTime createdAt;
  final int likesCount;
  final int commentsCount;
  final bool isLiked;
  final bool isSaved;
  final List<String> mediaUrls;

  const PostModel({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.authorRole,
    this.authorImage,
    required this.content,
    required this.category,
    required this.visibility,
    required this.createdAt,
    required this.likesCount,
    required this.commentsCount,
    required this.isLiked,
    required this.isSaved,
    required this.mediaUrls,
  });

  factory PostModel.fromMap(
    Map<String, dynamic> map, {
    String currentUserId = '',
    int likesCount = 0,
    int commentsCount = 0,
    bool isLiked = false,
    bool isSaved = false,
    List<String> mediaUrls = const [],
  }) {
    final profileRaw = map['profiles'];
    Map<String, dynamic>? profile;
    if (profileRaw is Map<String, dynamic>) {
      profile = profileRaw;
    } else if (profileRaw is List && profileRaw.isNotEmpty) {
      profile = profileRaw.first as Map<String, dynamic>?;
    }

    final name = profile?['full_name']?.toString();
    final role = profile?['role']?.toString();

    return PostModel(
      id: map['id']?.toString() ?? '',
      authorId: map['author_id']?.toString() ?? '',
      authorName: (name == null || name.trim().isEmpty)
          ? 'Department Member'
          : name,
      authorRole: (role == null || role.trim().isEmpty) ? 'student' : role,
      authorImage: profile?['profile_image']?.toString(),
      content: map['content']?.toString() ?? '',
      category: map['category']?.toString() ?? 'general',
      visibility: map['visibility']?.toString() ?? 'public',
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      likesCount: likesCount,
      commentsCount: commentsCount,
      isLiked: isLiked,
      isSaved: isSaved,
      mediaUrls: mediaUrls,
    );
  }

  PostModel copyWith({
    int? likesCount,
    int? commentsCount,
    bool? isLiked,
    bool? isSaved,
  }) {
    return PostModel(
      id: id,
      authorId: authorId,
      authorName: authorName,
      authorRole: authorRole,
      authorImage: authorImage,
      content: content,
      category: category,
      visibility: visibility,
      createdAt: createdAt,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
      mediaUrls: mediaUrls,
    );
  }
}
