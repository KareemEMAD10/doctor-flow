import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chat_message.dart';


class ChatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<QuerySnapshot> getChats(String userId) {
    return _db
        .collection('chats')
        .where('participants', arrayContains: userId)
        .orderBy('last_timestamp', descending: true)
        .snapshots();
  }


  Future<String?> getChatIdByParticipants(String user1Id, String user2Id) async {
    final participants = [user1Id, user2Id]..sort();

    final query = await _db.collection('chats')
        .where('participants', isEqualTo: participants)
        .limit(1)
        .get();

    return query.docs.isNotEmpty ? query.docs.first.id : null;
  }


  Future<String> createOrGetChat(String currentUserId, String otherUserId) async {
    final chatId = await getChatIdByParticipants(currentUserId, otherUserId);

    if (chatId != null) {
      return chatId;
    }


    final participants = [currentUserId, otherUserId]..sort();
    final newChat = await _db.collection('chats').add({
      'participants': participants,
      'last_message': '',
      'last_timestamp': Timestamp.now(),
      'unread_count': {
        currentUserId: 0,
        otherUserId: 0,
      }
    });
    return newChat.id;
  }

  Stream<List<ChatMessage>> getMessages(String chatId) {
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => ChatMessage.fromFirestore(doc)).toList());
  }

  Future<void> sendMessage(String chatId, ChatMessage message, String receiverId) async {
    final messagesRef = _db.collection('chats').doc(chatId).collection('messages');

    await messagesRef.add(message.toMap());

    await _db.collection('chats').doc(chatId).update({
      'last_message': message.text,
      'last_timestamp': message.timestamp,
      'last_sender_id': message.senderId,
      'unread_count.$receiverId': FieldValue.increment(1),
      'readBy': [message.senderId],
    });
  }


  Future<void> markMessagesAsRead(String chatId, String userId) async {

    final allMessages = await _db
        .collection('chats').doc(chatId).collection('messages')
        .get();

    final batch = _db.batch();

    for (var doc in allMessages.docs) {
      final message = ChatMessage.fromFirestore(doc);


      if (message.senderId != userId && !message.readBy.contains(userId)) {
        batch.update(doc.reference, {
          'readBy': FieldValue.arrayUnion([userId]),
        });
      }
    }
    await batch.commit();

    await _db.collection('chats').doc(chatId).update({
      'unread_count.$userId': 0,
    });
  }
}