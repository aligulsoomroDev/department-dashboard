class ResourceModel {
  final String id;
  final String title;
  final String? description;
  final String subjectId;
  final String uploaderId;
  final String storagePath;
  final String originalFilename;
  final int fileSize;
  final String mimeType;
  final String status; // pending, approved, rejected
  final String? approvedBy;
  final DateTime? approvedAt;
  final String? rejectionReason;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ResourceModel({
    required this.id,
    required this.title,
    this.description,
    required this.subjectId,
    required this.uploaderId,
    required this.storagePath,
    required this.originalFilename,
    required this.fileSize,
    required this.mimeType,
    required this.status,
    this.approvedBy,
    this.approvedAt,
    this.rejectionReason,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ResourceModel.fromMap(Map<String, dynamic> map) {
    return ResourceModel(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String?,
      subjectId: map['subject_id'] as String,
      uploaderId: map['uploader_id'] as String,
      storagePath: map['storage_path'] as String,
      originalFilename: map['original_filename'] as String,
      fileSize: (map['file_size'] as num).toInt(),
      mimeType: map['mime_type'] as String,
      status: map['status'] as String? ?? 'pending',
      approvedBy: map['approved_by'] as String?,
      approvedAt: map['approved_at'] != null
          ? DateTime.parse(map['approved_at'] as String)
          : null,
      rejectionReason: map['rejection_reason'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'subject_id': subjectId,
      'uploader_id': uploaderId,
      'storage_path': storagePath,
      'original_filename': originalFilename,
      'file_size': fileSize,
      'mime_type': mimeType,
      'status': status,
      'approved_by': approvedBy,
      'approved_at': approvedAt?.toIso8601String(),
      'rejection_reason': rejectionReason,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
