import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../view_models/auth_vm.dart';
import 'chats_list_screen.dart';
import 'users_list_screen.dart';

class ChatsListWrapper extends StatelessWidget {
  const ChatsListWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthViewModel>(context).currentUser;
    if (user == null) return const Center(child: Text('User not logged in.'));

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الدردشة'),
          automaticallyImplyLeading: false,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'الدردشات الأخيرة'),
              Tab(text: 'مستخدمين جدد'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ChatsListScreen(currentUserId: user.uid),
            UsersListScreen(
              currentUserId: user.uid,
              currentUserRole: user.role,
            ),
          ],
        ),
      ),
    );
  }
}