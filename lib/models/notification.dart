import '../utils/firestore_date.dart';

class NotificationModel {
  final String id;
  final String userId;
  final String title;
  final String message;
  final bool isRead;
  final DateTime createdAt;
  final String? senderId;
  final String? type;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.isRead,
    required this.createdAt,
    this.senderId,
    this.type,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: (json['notification_id'] ?? json['id'] ?? '').toString(),
      userId: (json['user_id'] ?? '').toString(),
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      isRead: json['is_read'] == 1 || json['is_read'] == true || json['is_read'] == 'Yes',
      createdAt: parseFirestoreDate(json['created_at']),
      senderId: json['sender_id'],
      type: json['type'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'notification_id': id,
      'user_id': userId,
      'title': title,
      'message': message,
      'is_read': isRead ? 'Yes' : 'No',
      'created_at': createdAt.toIso8601String(),
      if (senderId != null) 'sender_id': senderId,
      if (type != null) 'type': type,
    };
  }
}
