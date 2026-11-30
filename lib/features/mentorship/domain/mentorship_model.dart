class MentorshipModel {
  final String id;
  final String studentId;
  final String mentorId;
  final String studentName;
  final String mentorName;
  final String subject;
  final String message;
  final String status; // pending, accepted, rejected, completed
  final DateTime createdAt;

  const MentorshipModel({
    required this.id,
    required this.studentId,
    required this.mentorId,
    required this.studentName,
    required this.mentorName,
    required this.subject,
    required this.message,
    required this.status,
    required this.createdAt,
  });

  factory MentorshipModel.fromMap(Map<String, dynamic> map) {
    final student = map['student'] as Map<String, dynamic>? ?? map['profiles'] as Map<String, dynamic>?;
    final mentor = map['mentor'] as Map<String, dynamic>?;

    return MentorshipModel(
      id: map['id'] as String,
      studentId: map['student_id'] as String,
      mentorId: map['mentor_id'] as String,
      studentName: student?['full_name'] as String? ?? 'Student',
      mentorName: mentor?['full_name'] as String? ?? 'Mentor',
      subject: map['subject'] as String? ?? '',
      message: map['message'] as String? ?? '',
      status: map['status'] as String? ?? 'pending',
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
    );
  }
}
