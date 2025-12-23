import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/app_user.dart';
import '../../core/app_colors.dart';
import 'package:intl/intl.dart';

class EmployeeDataView extends StatelessWidget {
  final AppUser user;
  const EmployeeDataView({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    String roleName = user.role == 'doctor' ? 'الطبيب' : 'الممرض';

    return Scaffold(
      appBar: AppBar(
        title: Text('بياناتي الإدارية - $roleName'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('البيانات الأساسية'),
            _buildInfoCard(
              children: [
                _buildDataRow(
                    'الراتب الأساسي الشهري',
                    user.salary != null ? '${NumberFormat.currency(symbol: '', decimalDigits: 0).format(user.salary!)}' : 'غير محدد',
                    Icons.money_outlined
                ),
                _buildDataRow(
                    'ساعات العمل الأسبوعية',
                    user.workingHoursWeekly != null ? '${user.workingHoursWeekly} ساعة' : 'غير محدد',
                    Icons.schedule
                ),
                _buildDataRow('التخصص/القسم', user.specialization ?? 'غير محدد', Icons.work),
              ],
            ),

            const SizedBox(height: 20),

            _buildSectionTitle('سجل الخصومات والزيادات'),
            _buildTransactionHistory(),

            const SizedBox(height: 20),

            _buildSectionTitle('تقييمات الأداء'),
            _buildPerformanceReports(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
      ),
    );
  }

  Widget _buildInfoCard({required List<Widget> children}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(children: children),
      ),
    );
  }

  Widget _buildDataRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: AppColors.secondary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Text(value),
        ],
      ),
    );
  }

  Widget _buildTransactionHistory() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('transactions')
          .where('user_id', isEqualTo: user.uid)
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Text('لا توجد سجلات خصومات أو زيادات حتى الآن.');
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final doc = snapshot.data!.docs[index];
            final data = doc.data() as Map<String, dynamic>;
            final isBonus = data['type'] == 'bonus';
            final color = isBonus ? Colors.green.shade700 : Colors.red.shade700;
            final icon = isBonus ? Icons.add_circle : Icons.remove_circle;
            final amount = data['amount'] != null ? NumberFormat.currency(symbol: '', decimalDigits: 0).format(data['amount']) : '0';
            final timestamp = (data['timestamp'] as Timestamp?)?.toDate();

            return Card(
              color: color.withOpacity(0.1),
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: ListTile(
                leading: Icon(icon, color: color),
                title: Text(
                  isBonus ? 'زيادة: $amount' : 'خصم: $amount',
                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'السبب: ${data['reason']}\nالتاريخ: ${timestamp != null ? DateFormat('yyyy/MM/dd').format(timestamp) : 'غير معروف'}',
                ),
                isThreeLine: true,
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPerformanceReports() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('user_reports')
          .where('user_id', isEqualTo: user.uid)
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Text('لا توجد تقييمات أداء من المشرف حتى الآن.');
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final doc = snapshot.data!.docs[index];
            final data = doc.data() as Map<String, dynamic>;
            final timestamp = (data['timestamp'] as Timestamp?)?.toDate();

            return Card(
              elevation: 1,
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: ExpansionTile(
                title: Text(
                  'تقييم أداء بتاريخ: ${timestamp != null ? DateFormat('yyyy/MM/dd').format(timestamp) : 'غير معروف'}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                leading: const Icon(Icons.star_rate, color: AppColors.secondary),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      data['report_text'] ?? 'لا يوجد نص تقرير.',
                      style: const TextStyle(fontSize: 15, height: 1.5),
                      textAlign: TextAlign.start,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}