class AnnouncementModel {
  final String id;
  final String title;
  final String body;
  final String authorId;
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
    required this.audience,
    this.classId,
    this.subjectId,
    required this.publishedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AnnouncementModel.fromMap(Map<String, dynamic> map) {
    return AnnouncementModel(
      id: map['id'] as String,
      title: map['title'] as String,
      body: map['body'] as String,
      authorId: map['author_id'] as String,
      audience: map['audience'] as String? ?? 'department',
      classId: map['class_id'] as String?,
      subjectId: map['subject_id'] as String?,
      publishedAt: DateTime.parse(map['published_at'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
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
