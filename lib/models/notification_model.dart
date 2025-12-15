
import 'bhw_model.dart';

class NotificationModel {
  final int id;
  final int parentId;
  final String title;
  final String message;
  final String type; 
  final bool isRead;
  final DateTime? readAt;
  final int? sentBy;
  final DateTime createdAt;
  final BhwModel? sender;

  NotificationModel({
    required this.id,
    required this.parentId,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    this.readAt,
    this.sentBy,
    required this.createdAt,
    this.sender,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      parentId: json['parent_id'],
      title: json['title'],
      message: json['message'],
      type: json['type'],
      isRead: json['is_read'] ?? false,
      readAt: json['read_at'] != null ? DateTime.parse(json['read_at']) : null,
      sentBy: json['sent_by'],
      createdAt: DateTime.parse(json['created_at']),
      sender: json['sender'] != null ? BhwModel.fromJson(json['sender']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'parent_id': parentId,
      'title': title,
      'message': message,
      'type': type,
      'is_read': isRead,
      'read_at': readAt?.toIso8601String(),
      'sent_by': sentBy,
      'created_at': createdAt.toIso8601String(),
    };
  }
}