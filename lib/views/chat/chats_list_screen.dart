import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../view_models/chat_vm.dart';
import '../../services/user_service.dart';
import '../../core/app_colors.dart';
import 'chat_room_screen.dart';

class ChatsListScreen extends StatelessWidget {
  final String currentUserId;
  const ChatsListScreen({super.key, required this.currentUserId});

  @override
  Widget build(BuildContext context) {
    final chatVm = Provider.of<ChatViewModel>(context);
    final userService = UserService();

    return StreamBuilder<QuerySnapshot>(
      stream: chatVm.getChatsStream(currentUserId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('خطأ في جلب الدردشات: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('لا يوجد دردشات حاليًا.'));
        }

        final chats = snapshot.data!.docs;

        return ListView.builder(
          itemCount: chats.length,
          itemBuilder: (context, index) {
            final chatDoc = chats[index];
            final chatData = chatDoc.data() as Map<String, dynamic>;
            final participants = List<String>.from(chatData['participants']);
            final otherUserId = participants.firstWhere((id) => id != currentUserId);
            final unreadCounts = chatData['unread_count'] as Map<String, dynamic>?;
            final unreadCount = unreadCounts != null ? (unreadCounts[currentUserId] as num? ?? 0).toInt() : 0;

            return FutureBuilder(
              future: userService.getUserById(otherUserId),
              builder: (context, userSnapshot) {
                if (!userSnapshot.hasData) {
                  return ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: const Text('...تحميل المستخدم'),
                    subtitle: Text(chatData['last_message'] ?? 'بدء محادثة'),
                  );
                }

                final otherUser = userSnapshot.data!;

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary,
                    backgroundImage: otherUser.photoUrl != null ? NetworkImage(otherUser.photoUrl!) : null,
                    child: otherUser.photoUrl == null
                        ? Text(otherUser.name[0].toUpperCase(), style: const TextStyle(color: AppColors.textLight))
                        : null,
                  ),
                  title: Text(otherUser.name, style: TextStyle(fontWeight: unreadCount > 0 ? FontWeight.bold : FontWeight.normal)),
                  subtitle: Text(chatData['last_message'] ?? 'بدء محادثة', maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: unreadCount > 0
                      ? CircleAvatar(
                    radius: 12,
                    backgroundColor: AppColors.secondary,
                    child: Text(
                      unreadCount.toString(),
                      style: const TextStyle(color: AppColors.textLight, fontSize: 10),
                    ),
                  )
                      : null,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ChatRoomScreen(
                          chatId: chatDoc.id,
                          otherUser: otherUser,
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}