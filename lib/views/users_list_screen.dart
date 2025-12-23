import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/locator.dart';
import '../../services/user_service.dart';
import '../../models/app_user.dart';
import '../../views/widgets/loader.dart';
import '../views/widgets/custom_textfield.dart';
import '../../view_models/dashboard_vm.dart';
import 'patient_details_screen.dart';

class UsersListScreen extends StatefulWidget {
  const UsersListScreen({super.key});

  @override
  State<UsersListScreen> createState() => _UsersListScreenState();
}

class _UsersListScreenState extends State<UsersListScreen> {
  final UserService _userService = locator<UserService>();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<String> _roles = ['doctor', 'nurse', 'patient'];

  Future<void> _deleteUser(AppUser user) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Deletion'),
        content: Text('Are you sure you want to delete user ${user.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      await _userService.deleteUser(user.uid);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('${user.name} deleted successfully.'),
        ));
      }
    }
  }

  List<AppUser> _filterUsers(List<AppUser> users) {
    if (_searchQuery.isEmpty) return users;
    return users.where((user) {
      final nameLower = user.name.toLowerCase();
      final emailLower = user.email.toLowerCase();
      final searchLower = _searchQuery.toLowerCase();
      return nameLower.contains(searchLower) || emailLower.contains(searchLower);
    }).toList();
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: CustomTextField(
              controller: _searchController,
              labelText: 'Search by Name or Email',
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          ..._roles.map((role) {
            return _buildUsersSection(role);
          }).toList(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إدارة المستخدمين')),
      body: Consumer<DashboardViewModel>(
        builder: (context, vm, child) {
          if (vm.isLoadingUsers) {
            return const Center(child: Loader());
          }
          return _buildContent();
        },
      ),
    );
  }

  Widget _buildUsersSection(String role) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Text(
          '${role.toUpperCase()}S',
          style: Theme.of(context).textTheme.headlineSmall!.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const Divider(),

        StreamBuilder<List<AppUser>>(
          stream: _userService.getUsersByRole(role),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Loader();
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Text('No $role users found.');
            }

            final filteredUsers = _filterUsers(snapshot.data!);

            if (filteredUsers.isEmpty && _searchQuery.isNotEmpty) {
              return Text('No $role users match "$_searchQuery".');
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredUsers.length,
              itemBuilder: (context, index) {
                final user = filteredUsers[index];
                final initial = user.name.isNotEmpty
                    ? user.name[0].toUpperCase()
                    : '?';
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(initial),
                    ),
                    title: Text(user.name.isNotEmpty ? user.name : 'No Name Provided', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(user.email),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_forever, color: Colors.red),
                      onPressed: () => _deleteUser(user),
                    ),
                    onTap: () {
                      if (user.role == 'patient') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PatientDetailsScreen(patient: user),
                          ),
                        );
                      }
                    },
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}