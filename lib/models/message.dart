import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String id;
  final String? requestId;
  final String senderId;
  final String? receiverId;
  final String content;
  final DateTime createdAt;
  final bool isRead;

  Message({
    required this.id,
    this.requestId,
    required this.senderId,
    this.receiverId,
    required this.content,
    required this.createdAt,
    required this.isRead,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: (json['message_id'] ?? json['id'] ?? '').toString(),
      requestId: json['request_id']?.toString(),
      senderId: (json['sender_id'] ?? '').toString(),
      receiverId: json['receiver_id']?.toString(),
      content: json['content'] ?? json['message'] ?? '',
      createdAt: _parseDate(json['created_at'] ?? json['sent_at']),
      isRead: json['is_read'] == 1 || json['is_read'] == true || json['is_read'] == 'Yes',
    );
  }

  /// Safely parses Firestore Timestamp, ISO String, or returns DateTime.now()
  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }

  Map<String, dynamic> toJson() {
    return {
      'message_id': id,
      'request_id': requestId,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'content': content,
      'created_at': createdAt.toIso8601String(),
      'is_read': isRead ? 'Yes' : 'No',
    };
  }
}
