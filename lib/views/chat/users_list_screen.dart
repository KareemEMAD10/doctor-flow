import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/app_user.dart';
import '../../services/user_service.dart';
import '../../core/app_colors.dart';
import 'chat_room_screen.dart';
import '../../view_models/chat_vm.dart';
import 'package:rxdart/rxdart.dart';
import 'dart:async';

class UsersListScreen extends StatelessWidget {
  final String currentUserId;
  final String currentUserRole;

  const UsersListScreen({
    super.key,
    required this.currentUserId,
    required this.currentUserRole
  });

  Stream<List<AppUser>> getChatUsersStream(UserService userService) {
    List<String> rolesToFetch;

    if (currentUserRole == 'patient') {
      rolesToFetch = ['doctor', 'nurse'];
    } else if (currentUserRole == 'admin') {
      rolesToFetch = ['doctor', 'nurse', 'patient', 'admin'];
    } else {
      rolesToFetch = ['doctor', 'nurse', 'patient'];
    }

    final streams = rolesToFetch.map((role) => userService.getUsers(role: role)).toList();

    return Rx.zip(streams, (List<List<AppUser>> lists) {
      return lists.expand((list) => list).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final userService = UserService();
    final chatVm = Provider.of<ChatViewModel>(context, listen: false);

    return StreamBuilder<List<AppUser>>(
      stream: getChatUsersStream(userService),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('خطأ: ${snapshot.error}'));
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('لا يوجد مستخدمون في النظام.'));
        }

        final users = snapshot.data!.where((user) => user.uid != currentUserId).toList();

        if (users.isEmpty) {
          return const Center(child: Text('لا يوجد مستخدمون آخرون لبدء محادثة.'));
        }

        return ListView.builder(
          itemCount: users.length,
          itemBuilder: (context, index) {
            final user = users[index];
            final initial = user.name.isNotEmpty
                ? user.name[0].toUpperCase()
                : '?';

            return Card(
              margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primaryDark,
                  backgroundImage: user.photoUrl != null ? NetworkImage(user.photoUrl!) : null,
                  child: user.photoUrl == null
                      ? Text(initial, style: const TextStyle(color: AppColors.textLight))
                      : null,
                ),
                title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(user.role.toUpperCase()),
                trailing: const Icon(Icons.message_outlined, color: AppColors.primary),
                onTap: () async {

                  final chatId = await chatVm.createOrGetChat(currentUserId, user.uid);

                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ChatRoomScreen(
                        chatId: chatId,
                        otherUser: user,
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}