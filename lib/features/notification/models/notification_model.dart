class NotificationModel {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String type;
  bool isRead;
  final String? actionRoute;
  final String? actionId;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    required this.isRead,
    this.actionRoute,
    this.actionId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'userId': userId, 'title': title, 'body': body,
    'type': type, 'isRead': isRead, 'actionRoute': actionRoute,
    'actionId': actionId, 'createdAt': createdAt.toIso8601String(),
  };

  String get iconEmoji => switch (type) {
    'request' => '🔧',
    'promo' => '🎉',
    'status' => '📍',
    _ => '🔔',
  };
}
