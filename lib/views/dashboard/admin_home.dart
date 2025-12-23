import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../users_list_screen.dart';

class AdminHome extends StatelessWidget {
  const AdminHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'لوحة تحكم المشرف (Admin)',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
            ),
            const Divider(),
            _buildAdminCard(
              context,
              title: 'إدارة المستخدمين',
              subtitle: 'عرض وحذف الأطباء، الممرضين، والمرضى.',
              icon: Icons.group_add,
              color: AppColors.adminRole,
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (context) => const UsersListScreen()));
              },
            ),
            const SizedBox(height: 10),

          ],
        ),
      ),
    );
  }

  Widget _buildAdminCard(BuildContext context, {required String title, required String subtitle, required IconData icon, required Color color, required VoidCallback onTap}) {
    return Card(
      elevation: 5,
      child: ListTile(
        leading: Icon(icon, size: 40, color: color),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}