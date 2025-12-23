import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../view_models/auth_vm.dart';
import '../core/app_colors.dart';
import 'widgets/custom_button.dart';
import '../views/widgets/custom_textfield.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _specializationController;

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthViewModel>(context, listen: false).currentUser;
    _nameController = TextEditingController(text: user?.name ?? '');
    _phoneController = TextEditingController(text: user?.phoneNumber ?? '');
    _specializationController = TextEditingController(text: user?.specialization ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _specializationController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile(BuildContext context) async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final authVm = Provider.of<AuthViewModel>(context, listen: false);

      Map<String, dynamic> updatedData = {
        'name': _nameController.text,
        'phoneNumber': _phoneController.text,
      };

      if (authVm.currentUser?.role == 'doctor' || authVm.currentUser?.role == 'nurse') {
        updatedData['specialization'] = _specializationController.text;
      }

      await authVm.updateUserProfile(
        updatedData,
        context,
      );

      if (context.mounted && !authVm.isLoading) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authVm = Provider.of<AuthViewModel>(context);
    final user = authVm.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: Text('خطأ في بيانات المستخدم.')));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('تعديل الملف الشخصي'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // حقل الاسم
              CustomTextField(
                controller: _nameController,
                labelText: 'الاسم الكامل',
                icon: Icons.person,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الرجاء إدخال الاسم';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),


              CustomTextField(
                controller: _phoneController,
                labelText: 'رقم الهاتف',
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 20),


              if (user.role == 'doctor' || user.role == 'nurse')
                Padding(
                  padding: const EdgeInsets.only(bottom: 20.0),
                  child: CustomTextField(
                    controller: _specializationController,
                    labelText: 'التخصص',
                    icon: Icons.medical_services,
                  ),
                ),

              const SizedBox(height: 30),


              CustomButton(
                text: authVm.isLoading ? 'جاري الحفظ...' : 'حفظ التعديلات',
                onPressed: authVm.isLoading ? null : () => _saveProfile(context),
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}