import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../models/app_user.dart';
import '../../view_models/auth_vm.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_textfield.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _specializationController = TextEditingController();
  String _selectedRole = 'patient';
  String? _selectedGender;
  final List<String> _roles = ['patient', 'doctor', 'nurse'];

  Future<void> _register() async {
    if (_formKey.currentState!.validate()) {
      final authVm = Provider.of<AuthViewModel>(context, listen: false);

      final newUser = AppUser(
        uid: '',
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        role: _selectedRole,
        phoneNumber: _phoneController.text.trim().isNotEmpty ? _phoneController.text.trim() : null,
        photoUrl: null,
        age: null,
        doctorId: _selectedRole == 'patient' ? 'TBD' : null,
        nurseId: _selectedRole == 'patient' ? 'TBD' : null,
        specialization: _specializationController.text.trim().isNotEmpty ? _specializationController.text.trim() : null,
        salary: null,
        dob: null,
        gender: _selectedGender,
      );

      final success = await authVm.signUp(
        email: newUser.email,
        password: _passwordController.text.trim(),
        user: newUser,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إنشاء الحساب بنجاح. الرجاء تسجيل الدخول.')),
        );
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(authVm.errorMessage ?? 'فشل إنشاء الحساب.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authVm = Provider.of<AuthViewModel>(context);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final primaryTextColor = isDarkMode ? AppColors.textLight : AppColors.textDark;
    final primaryAccentColor = isDarkMode ? AppColors.tealAccent : AppColors.primaryDark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      appBar: AppBar(
        title: const Text('إنشاء حساب جديد'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomTextField(
                  controller: _nameController,
                  labelText: 'الاسم الكامل',
                  icon: Icons.person,
                  validator: (val) => val!.isEmpty ? 'مطلوب إدخال الاسم' : null,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _emailController,
                  labelText: 'البريد الإلكتروني',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (val) => val!.isEmpty || !val.contains('@') ? 'بريد إلكتروني غير صحيح' : null,
                ),

                const SizedBox(height: 16),
                CustomTextField(
                  controller: _passwordController,
                  labelText: 'كلمة المرور (6 أحرف فأكثر)',
                  icon: Icons.lock_outline,
                  isPassword: true,
                  validator: (val) => val!.length < 6 ? 'كلمة المرور قصيرة جداً' : null,
                ),

                const SizedBox(height: 24),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5.0),
                  child: Text('نوع الحساب',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: primaryTextColor
                      )
                  ),
                ),

                const SizedBox(height: 8),

                DropdownButtonFormField<String>(
                  value: _selectedRole,
                  style: TextStyle(color: primaryTextColor, fontSize: 16),
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.group, color: primaryTextColor),
                  ),
                  items: _roles.map((role) {
                    return DropdownMenuItem(
                      value: role,
                      child: Text(
                        role.toUpperCase(),
                        style: TextStyle(color: primaryTextColor),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedRole = value!;
                    });
                  },
                ),

                const SizedBox(height: 24),

                if (_selectedRole == 'doctor' || _selectedRole == 'nurse')
                  Column(
                    children: [
                      CustomTextField(
                        controller: _specializationController,
                        labelText: 'التخصص',
                        icon: Icons.local_hospital_outlined,
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),

                CustomTextField(
                  controller: _phoneController,
                  labelText: 'رقم الهاتف (اختياري)',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),

                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedGender,
                  style: TextStyle(color: primaryTextColor, fontSize: 16),
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.people_outline, color: primaryTextColor),
                    labelText: 'النوع (اختياري)',
                  ),
                  items: ['male', 'female', 'other'].map((gender) {
                    return DropdownMenuItem(
                      value: gender,
                      child: Text(gender, style: TextStyle(color: primaryTextColor)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedGender = value;
                    });
                  },
                ),

                const SizedBox(height: 40),
                CustomButton(
                  text: 'إنشاء حساب',
                  onPressed: _register,
                  isLoading: authVm.isLoading,
                ),

                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('هل لديك حساب بالفعل؟', style: TextStyle(color: primaryTextColor)),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: Text(
                        'تسجيل الدخول',
                        style: TextStyle(color: primaryAccentColor, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}