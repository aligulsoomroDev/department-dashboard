class UserProfile {
  final String id;
  final String fullName;
  final String email;
  final String role; // student, cr, teacher, chairperson
  final String department;
  final int? semester;
  final String? rollNumber;
  final String accountStatus; // pending, active, suspended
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
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  UserProfile copyWith({
    String? fullName,
    String? department,
    int? semester,
    String? rollNumber,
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
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
