import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../core/app_colors.dart';
import '../users_list_screen.dart';

class AppDrawer extends StatelessWidget {
  final AppUser currentUser;
  final VoidCallback onLogout;

  const AppDrawer({
    super.key,
    required this.currentUser,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(currentUser.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            accountEmail: Text('${currentUser.email} (${currentUser.role.toUpperCase()})'),
            currentAccountPicture: CircleAvatar(
              backgroundColor: AppColors.textLight,
              backgroundImage: currentUser.photoUrl != null
                  ? NetworkImage(currentUser.photoUrl!)
                  : null,
              child: currentUser.photoUrl == null
                  ? Text(currentUser.name[0].toUpperCase(), style: const TextStyle(fontSize: 40, color: AppColors.primary))
                  : null,
            ),
            decoration: const BoxDecoration(
              color: AppColors.primaryDark,
            ),
          ),

          if (currentUser.role == 'admin') ...[
            _buildDrawerItem(
              icon: Icons.people_alt,
              title: 'إدارة المستخدمين',
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const UsersListScreen()),
                );
              },
            ),
            const Divider(),
          ],

          _buildDrawerItem(
            icon: Icons.logout,
            title: 'تسجيل الخروج',
            color: AppColors.error,
            onTap: onLogout,
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color color = AppColors.textDark,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(color: color)),
      onTap: onTap,
    );
  }
}