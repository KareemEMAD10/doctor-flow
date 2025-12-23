import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chat_message.dart';
import '../services/chat_service.dart';
import '../services/user_service.dart';

class ChatViewModel with ChangeNotifier {
  final ChatService _chatService = ChatService();
  final UserService _userService = UserService();

  Stream<QuerySnapshot> getChatsStream(String userId) {
    return _chatService.getChats(userId);
  }

  Stream<List<ChatMessage>> getMessagesStream(String chatId) {
    return _chatService.getMessages(chatId);
  }

  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String receiverId,
    required String text,
  }) async {
    final message = ChatMessage(
      msgId: '',
      senderId: senderId,
      text: text,
      timestamp: Timestamp.now(),
      readBy: [senderId],
    );
    await _chatService.sendMessage(chatId, message, receiverId);
  }

  Future<String> createOrGetChat(String currentUserId, String otherUserId) async {
    return _chatService.createOrGetChat(currentUserId, otherUserId);
  }

  Future<void> markAsRead(String chatId, String userId) async {
    await _chatService.markMessagesAsRead(chatId, userId);
  }
}