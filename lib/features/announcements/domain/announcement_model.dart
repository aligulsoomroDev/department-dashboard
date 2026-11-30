class AnnouncementModel {
  final String id;
  final String title;
  final String body;
  final String authorId;
  final String? _authorName;
  final String? _authorRole;
  final String? authorImage;
  final String audience; // department, class, subject, all
  final String? classId;
  final String? subjectId;
  final DateTime publishedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AnnouncementModel({
    required this.id,
    required this.title,
    required this.body,
    required this.authorId,
    String? authorName,
    String? authorRole,
    this.authorImage,
    required this.audience,
    this.classId,
    this.subjectId,
    required this.publishedAt,
    required this.createdAt,
    required this.updatedAt,
  })  : _authorName = authorName,
        _authorRole = authorRole;

  String get authorName => (_authorName == null || _authorName!.trim().isEmpty)
      ? 'Department Authority'
      : _authorName!;
  String get authorRole => (_authorRole == null || _authorRole!.trim().isEmpty)
      ? 'teacher'
      : _authorRole!;

  factory AnnouncementModel.fromMap(Map<String, dynamic> map) {
    final profileRaw = map['profiles'];
    Map<String, dynamic>? profile;
    if (profileRaw is Map<String, dynamic>) {
      profile = profileRaw;
    } else if (profileRaw is List && profileRaw.isNotEmpty) {
      profile = profileRaw.first as Map<String, dynamic>?;
    }

    return AnnouncementModel(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      body: map['body']?.toString() ?? '',
      authorId: map['author_id']?.toString() ?? '',
      authorName: profile?['full_name']?.toString(),
      authorRole: profile?['role']?.toString(),
      authorImage: profile?['profile_image']?.toString(),
      audience: map['audience']?.toString() ?? 'department',
      classId: map['class_id']?.toString(),
      subjectId: map['subject_id']?.toString(),
      publishedAt: map['published_at'] != null
          ? DateTime.tryParse(map['published_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: map['updated_at'] != null
          ? DateTime.tryParse(map['updated_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'author_id': authorId,
      'audience': audience,
      'class_id': classId,
      'subject_id': subjectId,
      'published_at': publishedAt.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
