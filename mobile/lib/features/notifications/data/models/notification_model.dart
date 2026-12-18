class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    this.referenceType,
    this.referenceId,
    this.readAt,
    this.createdAt,
  });

  final int id;
  final String type;
  final String title;
  final String message;
  final String? referenceType;
  final int? referenceId;
  final String? readAt;
  final String? createdAt;

  bool get isRead => readAt != null && readAt!.isNotEmpty;

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: (json['id'] as num).toInt(),
      type: (json['type'] as String?) ?? 'info',
      title: (json['title'] as String?) ?? '',
      message: (json['message'] as String?) ?? '',
      referenceType: json['reference_type'] as String?,
      referenceId: (json['reference_id'] as num?)?.toInt(),
      readAt: json['read_at'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }
}

class NotificationListResponse {
  const NotificationListResponse({
    required this.items,
    required this.unreadCount,
  });

  final List<NotificationModel> items;
  final int unreadCount;
}
