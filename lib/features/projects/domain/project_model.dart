class ProjectModel {
  final String id;
  final String creatorId;
  final String creatorName;
  final String title;
  final String description;
  final String? objectives;
  final List<String> technologies;
  final int teamSize;
  final int currentMembers;
  final String projectCategory;
  final String status; // recruiting, in-progress, completed
  final DateTime createdAt;

  const ProjectModel({
    required this.id,
    required this.creatorId,
    required this.creatorName,
    required this.title,
    required this.description,
    this.objectives,
    required this.technologies,
    required this.teamSize,
    required this.currentMembers,
    required this.projectCategory,
    required this.status,
    required this.createdAt,
  });

  factory ProjectModel.fromMap(Map<String, dynamic> map) {
    final profileRaw = map['profiles'];
    Map<String, dynamic>? profile;
    if (profileRaw is Map<String, dynamic>) {
      profile = profileRaw;
    } else if (profileRaw is List && profileRaw.isNotEmpty) {
      profile = profileRaw.first as Map<String, dynamic>?;
    }

    final name = profile?['full_name']?.toString();

    return ProjectModel(
      id: map['id']?.toString() ?? '',
      creatorId: map['creator_id']?.toString() ?? '',
      creatorName: (name == null || name.trim().isEmpty)
          ? 'Department Member'
          : name,
      title: map['title']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      objectives: map['objectives']?.toString(),
      technologies: map['technologies'] != null
          ? List<String>.from(map['technologies'])
          : [],
      teamSize: (map['team_size'] as num?)?.toInt() ?? 4,
      currentMembers: (map['current_members'] as num?)?.toInt() ?? 1,
      projectCategory: map['project_category']?.toString() ?? 'software',
      status: map['status']?.toString() ?? 'recruiting',
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
