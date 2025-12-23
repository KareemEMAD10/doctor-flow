import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../view_models/auth_vm.dart';
import '../view_models/theme_vm.dart';
import '../core/app_colors.dart';
import 'widgets/custom_button.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authVm = Provider.of<AuthViewModel>(context);
    final user = authVm.currentUser;

    if (user == null) {
      return const Center(child: Text('الرجاء تسجيل الدخول.'));
    }

    Color roleColor = user.role == 'doctor'
        ? AppColors.doctorRole
        : user.role == 'nurse'
        ? AppColors.nurseRole
        : user.role == 'admin'
        ? AppColors.adminRole
        : AppColors.patientRole;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الملف الشخصي'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const EditProfileScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 60,
                backgroundColor: roleColor.withOpacity(0.2),
                backgroundImage: user.photoUrl != null ? NetworkImage(user.photoUrl!) : null,
                child: user.photoUrl == null
                    ? Icon(Icons.person, size: 60, color: roleColor)
                    : null,
              ),
              const SizedBox(height: 15),
              Text(
                user.name,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 5),
              Chip(
                label: Text(
                  user.role.toUpperCase(),
                  style: const TextStyle(color: AppColors.textLight, fontWeight: FontWeight.bold),
                ),
                backgroundColor: roleColor,
              ),
              const SizedBox(height: 30),

              Consumer<ThemeViewModel>(
                builder: (context, themeVm, child) {
                  return Card(
                    elevation: 3,
                    child: ListTile(
                      leading: const Icon(Icons.brightness_4, color: AppColors.secondary),
                      title: const Text('وضع العرض'),
                      trailing: DropdownButton<ThemeMode>(
                        value: themeVm.themeMode,
                        onChanged: (ThemeMode? newValue) {
                          if (newValue != null) {
                            themeVm.setThemeMode(newValue);
                          }
                        },
                        items: const [
                          DropdownMenuItem(
                            value: ThemeMode.system,
                            child: Text('النظام الافتراضي'),
                          ),
                          DropdownMenuItem(
                            value: ThemeMode.light,
                            child: Text('فاتح'),
                          ),
                          DropdownMenuItem(
                            value: ThemeMode.dark,
                            child: Text('داكن'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),

              Card(
                elevation: 3,
                child: ListTile(
                  leading: const Icon(Icons.email, color: AppColors.primary),
                  title: const Text('البريد الإلكتروني'),
                  subtitle: Text(user.email),
                ),
              ),
              Card(
                elevation: 3,
                child: ListTile(
                  leading: const Icon(Icons.phone, color: AppColors.primary),
                  title: const Text('رقم الهاتف'),
                  subtitle: Text(user.phoneNumber ?? 'غير متوفر'),
                ),
              ),

              if (user.specialization != null && (user.role == 'doctor' || user.role == 'nurse'))
                Card(
                  elevation: 3,
                  child: ListTile(
                    leading: const Icon(Icons.medical_services, color: AppColors.primary),
                    title: const Text('التخصص'),
                    subtitle: Text(user.specialization!),
                  ),
                ),
              const SizedBox(height: 40),

              CustomButton(
                text: 'تسجيل الخروج',
                onPressed: () => authVm.signOut(context),
                color: AppColors.error,
              ),
            ],
          ),
        ),
      ),
    );
  }
}