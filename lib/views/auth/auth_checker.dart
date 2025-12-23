import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../view_models/auth_vm.dart';
import '../dashboard/dashboard_screen.dart';
import 'login_screen.dart';

class AuthChecker extends StatelessWidget {
  const AuthChecker({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthViewModel>(
      builder: (context, authVm, child) {

        if (authVm.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (authVm.currentUser == null) {
          return const LoginScreen();
        }

        else {
          if (authVm.role == null) {
            return const Scaffold(
              body: Center(
                child: Text(
                  "خطأ: بيانات الدور مفقودة للمستخدم المسجل. يرجى مراجعة Firestore.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.red, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            );
          }

          return const DashboardScreen();
        }
      },
    );
  }
}