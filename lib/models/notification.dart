import 'package:cloud_firestore/cloud_firestore.dart';

class AppNotification {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String type;
  final String relatedId;
  final bool isRead;
  final Timestamp createdAt;
  final String senderId;

  AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    required this.relatedId,
    required this.isRead,
    required this.createdAt,
    required this.senderId,
  });

  factory AppNotification.fromMap(Map<String, dynamic> data, String id) {
    return AppNotification(
      id: id,
      userId: data['userId'] as String,
      title: data['title'] as String,
      body: data['body'] as String,
      type: data['type'] as String,
      relatedId: data['relatedId'] as String,
      isRead: data['isRead'] as bool,
      createdAt: data['created_at'] as Timestamp,
      senderId: data['senderId'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'body': body,
      'type': type,
      'relatedId': relatedId,
      'isRead': isRead,
      'created_at': createdAt,
      'senderId': senderId,
    };
  }
}