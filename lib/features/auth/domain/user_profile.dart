class UserProfile {
  final String id;
  final String fullName;
  final String email;
  final String role; // student, cr, teacher, chairperson
  final String department;
  final int? semester;
  final String? rollNumber;
  final String accountStatus; // pending, active, suspended
  final String? username;
  final String? profileImage;
  final String? coverImage;
  final String? batch;
  final String? bio;
  final String university;
  final String? githubUrl;
  final String? linkedinUrl;
  final String? portfolioUrl;
  final String availabilityStatus; // available, busy, mentors
  final String profileVisibility; // public, private
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.department,
    this.semester,
    this.rollNumber,
    required this.accountStatus,
    this.username,
    this.profileImage,
    this.coverImage,
    this.batch,
    this.bio,
    this.university = 'University',
    this.githubUrl,
    this.linkedinUrl,
    this.portfolioUrl,
    this.availabilityStatus = 'available',
    this.profileVisibility = 'public',
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] as String,
      fullName: map['full_name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      role: map['role'] as String? ?? 'student',
      department: map['department'] as String? ?? '',
      semester: map['semester'] != null
          ? (map['semester'] as num).toInt()
          : null,
      rollNumber: map['roll_number'] as String?,
      accountStatus: map['account_status'] as String? ?? 'active',
      username: map['username'] as String?,
      profileImage: map['profile_image'] as String?,
      coverImage: map['cover_image'] as String?,
      batch: map['batch'] as String?,
      bio: map['bio'] as String?,
      university: map['university'] as String? ?? 'University',
      githubUrl: map['github_url'] as String?,
      linkedinUrl: map['linkedin_url'] as String?,
      portfolioUrl: map['portfolio_url'] as String?,
      availabilityStatus: map['availability_status'] as String? ?? 'available',
      profileVisibility: map['profile_visibility'] as String? ?? 'public',
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'role': role,
      'department': department,
      'semester': semester,
      'roll_number': rollNumber,
      'account_status': accountStatus,
      'username': username,
      'profile_image': profileImage,
      'cover_image': coverImage,
      'batch': batch,
      'bio': bio,
      'university': university,
      'github_url': githubUrl,
      'linkedin_url': linkedinUrl,
      'portfolio_url': portfolioUrl,
      'availability_status': availabilityStatus,
      'profile_visibility': profileVisibility,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  UserProfile copyWith({
    String? fullName,
    String? department,
    int? semester,
    String? rollNumber,
    String? username,
    String? profileImage,
    String? coverImage,
    String? batch,
    String? bio,
    String? university,
    String? githubUrl,
    String? linkedinUrl,
    String? portfolioUrl,
    String? availabilityStatus,
    String? profileVisibility,
  }) {
    return UserProfile(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email,
      role: role,
      department: department ?? this.department,
      semester: semester ?? this.semester,
      rollNumber: rollNumber ?? this.rollNumber,
      accountStatus: accountStatus,
      username: username ?? this.username,
      profileImage: profileImage ?? this.profileImage,
      coverImage: coverImage ?? this.coverImage,
      batch: batch ?? this.batch,
      bio: bio ?? this.bio,
      university: university ?? this.university,
      githubUrl: githubUrl ?? this.githubUrl,
      linkedinUrl: linkedinUrl ?? this.linkedinUrl,
      portfolioUrl: portfolioUrl ?? this.portfolioUrl,
      availabilityStatus: availabilityStatus ?? this.availabilityStatus,
      profileVisibility: profileVisibility ?? this.profileVisibility,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
