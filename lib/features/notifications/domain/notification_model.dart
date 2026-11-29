class NotificationModel {
  final String id;
  final String recipientId;
  final String title;
  final String body;
  final String notificationType; // announcement, resource_approval, resource_rejection, general
  final String? relatedId;
  final DateTime? readAt;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.recipientId,
    required this.title,
    required this.body,
    required this.notificationType,
    this.relatedId,
    this.readAt,
    required this.createdAt,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'] as String,
      recipientId: map['recipient_id'] as String,
      title: map['title'] as String,
      body: map['body'] as String,
      notificationType: map['notification_type'] as String? ?? 'general',
      relatedId: map['related_id'] as String?,
      readAt: map['read_at'] != null
          ? DateTime.parse(map['read_at'] as String)
          : null,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'recipient_id': recipientId,
      'title': title,
      'body': body,
      'notification_type': notificationType,
      'related_id': relatedId,
      'read_at': readAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  bool get isRead => readAt != null;
}
