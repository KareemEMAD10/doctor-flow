import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../view_models/chat_vm.dart';
import '../../core/app_colors.dart';
import '../views/chat/chat_room_screen.dart';

class UserManagementCard extends StatelessWidget {
  final AppUser user;
  final String currentUserId;
  final ChatViewModel chatVm;
  final String currentUserRole;
  final VoidCallback? onDelete;
  final VoidCallback? onSetSalary;

  const UserManagementCard({
    super.key,
    required this.user,
    required this.currentUserId,
    required this.chatVm,
    required this.currentUserRole,
    this.onDelete,
    this.onSetSalary,
  });

  @override
  Widget build(BuildContext context) {
    final bool isAdmin = currentUserRole == 'admin';
    final Color roleColor = _getRoleColor(user.role);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: roleColor,
          backgroundImage: user.photoUrl != null ? NetworkImage(user.photoUrl!) : null,
          child: user.photoUrl == null
              ? Text(user.name.isNotEmpty ? user.name[0].toUpperCase() : '?', style: const TextStyle(color: AppColors.textLight))
              : null,
        ),
        title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.email),
            Text(user.role.toUpperCase(), style: TextStyle(color: roleColor, fontSize: 12)),
          ],
        ),
        trailing: isAdmin ? _buildAdminActions(context) : _buildGeneralActions(context),
        onTap: () async {
          final chatId = await chatVm.createOrGetChat(currentUserId, user.uid);
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ChatRoomScreen(chatId: chatId, otherUser: user),
            ),
          );
        },
      ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'admin':
        return AppColors.adminRole;
      case 'doctor':
        return AppColors.doctorRole;
      case 'nurse':
        return AppColors.nurseRole;
      case 'patient':
        return AppColors.patientRole;
      default:
        return AppColors.grey;
    }
  }

  Widget _buildGeneralActions(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.message_outlined, color: AppColors.primary),
      onPressed: () async {
      },
    );
  }

  Widget _buildAdminActions(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: (value) {
        if (value == 'chat') {
        } else if (value == 'salary' && onSetSalary != null) {
          onSetSalary!();
        } else if (value == 'delete' && onDelete != null) {
          onDelete!();
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(value: 'chat', child: Text('بدء دردشة')),
        if (user.role == 'doctor' || user.role == 'nurse')
          const PopupMenuItem(value: 'salary', child: Text('تحديد الراتب')),
        const PopupMenuItem(value: 'delete', child: Text('حذف المستخدم', style: TextStyle(color: AppColors.error))),
      ],
      icon: const Icon(Icons.more_vert),
    );
  }
}