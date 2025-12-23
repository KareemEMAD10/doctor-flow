import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../../models/app_user.dart';
import '../../../core/app_colors.dart';
import '../../../view_models/admin_vm.dart';
import 'add_user_form.dart';

class UserManagementView extends StatefulWidget {
  const UserManagementView({super.key});

  @override
  State<UserManagementView> createState() => _UserManagementViewState();
}

class _UserManagementViewState extends State<UserManagementView> {
  String _selectedRole = 'doctor';

  final List<String> _roles = ['doctor', 'nurse', 'patient'];
  final Map<String, String> _roleNames = {
    'doctor': 'الأطباء',
    'nurse': 'الممرضون',
    'patient': 'المرضى',
  };

  @override
  Widget build(BuildContext context) {
    final adminVm = Provider.of<AdminViewModel>(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildRoleDropdown(),

              ElevatedButton.icon(
                onPressed: _showAddUserDialog,
                icon: const Icon(Icons.person_add),
                label: const Text('إضافة مستخدم'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),

        const Divider(height: 1),

        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .where('role', isEqualTo: _selectedRole)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(child: Text('لا يوجد ${_roleNames[_selectedRole]} في النظام.'));
              }

              final users = snapshot.data!.docs.map(
                    (doc) => AppUser.fromFirestore(doc as DocumentSnapshot<Map<String, dynamic>>),
              ).toList();

              return ListView.builder(
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index];
                  return _buildUserListItem(user, adminVm);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRoleDropdown() {
    return DropdownButton<String>(
      value: _selectedRole,
      onChanged: (String? newValue) {
        if (newValue != null) {
          setState(() {
            _selectedRole = newValue;
          });
        }
      },
      items: _roles.map<DropdownMenuItem<String>>((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text('عرض: ${_roleNames[value]}', style: const TextStyle(fontSize: 16)),
        );
      }).toList(),
    );
  }

  Widget _buildUserListItem(AppUser user, AdminViewModel adminVm) {
    return ListTile(
      leading: const Icon(Icons.person_pin, color: AppColors.primary),
      title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(user.email),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.delete_forever, color: Colors.red),
            onPressed: adminVm.isLoading ? null : () => _confirmDeleteUser(user, adminVm),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteUser(AppUser user, AdminViewModel adminVm) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من حذف المستخدم ${user.name}؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              try {
                await adminVm.deleteUser(user.uid);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('✅ تم حذف المستخدم ${user.name} بنجاح.')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('❌ فشل الحذف: ${adminVm.errorMessage ?? 'خطأ غير معروف'}')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  void _showAddUserDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة مستخدم جديد'),
        content: SizedBox(
          width: MediaQuery.of(context).size.width * 0.8,
          child: const AddUserForm(),
        ),
        contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
        ],
      ),
    );
  }
}