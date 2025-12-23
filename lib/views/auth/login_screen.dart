import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../view_models/auth_vm.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_textfield.dart';
import 'register_screen.dart';
import 'auth_checker.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: '');
  final _passwordController = TextEditingController(text: '');

  Future<void> _login() async {
    if (_formKey.currentState!.validate()) {
      final authVm = Provider.of<AuthViewModel>(context, listen: false);

      final success = await authVm.signIn(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );

      if (success && mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const AuthChecker()),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(authVm.errorMessage ?? 'فشل تسجيل الدخول. تأكد من البريد وكلمة المرور.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authVm = Provider.of<AuthViewModel>(context);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? Theme.of(context).scaffoldBackgroundColor : AppColors.backgroundLight,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.medical_services_rounded,
                  size: 96,
                  color: AppColors.primary,
                ),

                const SizedBox(height: 16),
                Text(
                  'مرحباً بك في DocFlow',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? AppColors.textLight : AppColors.primaryDark,
                  ),
                ),

                const SizedBox(height: 48),


                CustomTextField(
                  controller: _emailController,
                  labelText: 'البريد الإلكتروني',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (val) => val!.isEmpty ? 'الرجاء إدخال البريد الإلكتروني' : null,
                ),

                const SizedBox(height: 16),

                CustomTextField(
                  controller: _passwordController,
                  labelText: 'كلمة المرور',
                  icon: Icons.lock_outline,
                  isPassword: true,
                  validator: (val) => val!.isEmpty ? 'الرجاء إدخال كلمة المرور' : null,
                ),

                const SizedBox(height: 32),
                CustomButton(
                  text: 'تسجيل الدخول',
                  onPressed: authVm.isLoading ? null : _login,
                  isLoading: authVm.isLoading,
                ),

                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'ليس لديك حساب؟',
                      style: TextStyle(color: isDarkMode ? AppColors.textLight : AppColors.textDark),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => const RegisterScreen()),
                        );
                      },
                      child: Text(
                        'إنشاء حساب جديد',
                        style: TextStyle(color: isDarkMode ? AppColors.tealAccent : AppColors.primaryDark, fontWeight: FontWeight.bold),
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