import 'package:flutter/material.dart';
import 'user_management_view.dart';
import 'salary_work_management_view.dart';
import 'reports_management_view.dart';

class AdminManagementScreen extends StatelessWidget {
  const AdminManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('لوحة تحكم المشرف'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(icon: Icon(Icons.group), text: 'إدارة المستخدمين'),
              Tab(icon: Icon(Icons.payments), text: 'الماليات والعمل'),
              Tab(icon: Icon(Icons.assessment), text: 'التقارير'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            UserManagementView(),
            SalaryWorkManagementView(),
            ReportsManagementView(),
          ],
        ),
      ),
    );
  }
}