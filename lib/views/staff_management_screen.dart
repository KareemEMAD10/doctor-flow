import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../view_models/dashboard_vm.dart';
import '../../models/app_user.dart';

class StaffManagementScreen extends StatelessWidget {
  const StaffManagementScreen({super.key});

  void _showEditStaffDialog(BuildContext context, AppUser user) {

    final TextEditingController salaryController = TextEditingController(text: user.salary?.toString() ?? '0');
    final TextEditingController hoursController = TextEditingController(text: user.workingHoursWeekly?.toString() ?? '0');

    final dashboardVm = Provider.of<DashboardViewModel>(context, listen: false);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('تعديل ${user.role} - ${user.name}'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                TextField(
                  controller: salaryController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'الراتب الشهري (بالعملة)'),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: hoursController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'ساعات العمل الأسبوعية'),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('إلغاء'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              onPressed: () {
                dashboardVm.updateStaffSalaryAndHours(
                  user.uid,
                  double.tryParse(salaryController.text) ?? 0.0,
                  int.tryParse(hoursController.text) ?? 0,
                ).then((_) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('تم تحديث بيانات ${user.name} بنجاح.')),
                  );
                  Navigator.of(context).pop();
                }).catchError((error) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('فشل التحديث: $error')),
                  );
                });
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.adminRole),
              child: const Text('حفظ التعديلات', style: TextStyle(color: AppColors.textLight)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStaffTable(BuildContext context, List<AppUser> staffList) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                'قائمة الأطباء والممرضين (${staffList.length})',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.secondary),
              ),
            ),

            // SingleChildScrollView الأفقي ضروري لـ DataTable
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 12,
                horizontalMargin: 10,
                columns: const [
                  DataColumn(label: Text('الاسم', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('الدور', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('الراتب', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('ساعات العمل', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('تعديل')),
                ],
                rows: staffList.map((user) {
                  return DataRow(cells: [
                    DataCell(Text(user.name)),
                    DataCell(Text(user.role)),
                    DataCell(Text('${user.salary?.toStringAsFixed(2) ?? 'N/A'} ج.م')),
                    DataCell(Text('${user.workingHoursWeekly ?? 'N/A'} س/أسبوع')),
                    DataCell(
                      IconButton(
                        icon: const Icon(Icons.edit, size: 20, color: AppColors.adminRole),
                        onPressed: () => _showEditStaffDialog(context, user),
                      ),
                    ),
                  ]);
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة الرواتب وساعات العمل'),
        backgroundColor: AppColors.adminRole,
      ),
      body: Consumer<DashboardViewModel>(
        builder: (context, dashboardVm, child) {
          if (dashboardVm.isLoadingUsers) {
            return const Center(child: CircularProgressIndicator());
          }

          final staffList = dashboardVm.allUsers
              .where((user) => user.role == 'doctor' || user.role == 'nurse')
              .toList();

          if (staffList.isEmpty) {
            return const Center(child: Text('لا يوجد موظفين لعرضهم.'));
          }

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'جدول إدارة بيانات الموظفين',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                  ),
                  const Divider(),
                  _buildStaffTable(context, staffList),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}