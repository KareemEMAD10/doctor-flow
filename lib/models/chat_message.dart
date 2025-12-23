import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String msgId;
  final String senderId;
  final String text;
  final Timestamp timestamp;
  final List<String> readBy;

  ChatMessage({
    required this.msgId,
    required this.senderId,
    required this.text,
    required this.timestamp,
    required this.readBy,
  });

  factory ChatMessage.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return ChatMessage(
      msgId: doc.id,
      senderId: data['senderId'] ?? '',
      text: data['text'] ?? '',
      timestamp: data['timestamp'] ?? Timestamp.now(),
      readBy: List<String>.from(data['readBy'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'text': text,
      'timestamp': timestamp,
      'readBy': readBy,
    };
  }
}