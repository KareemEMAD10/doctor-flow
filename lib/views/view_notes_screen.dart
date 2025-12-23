import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/note.dart';
import '../core/app_colors.dart';

class ViewNotesScreen extends StatelessWidget {
  final Note note;
  const ViewNotesScreen({super.key, required this.note});

  Color _getSeverityColor(String severity) {
    switch (severity) {
      case 'high':
        return AppColors.error;
      case 'medium':
        return AppColors.warning;
      case 'low':
      default:
        return AppColors.secondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm').format(note.createdAt.toDate());
    final Color primaryTextColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.white;

    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل الملاحظة'),
        backgroundColor: _getSeverityColor(note.severity),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15.0),
        child: Card(
          elevation: 8,
          color: Theme.of(context).cardColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), // 🚀 حواف أكثر استدارة
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (note.patientName != null)
                  _buildDetailRow(
                    context,
                    icon: Icons.personal_injury_outlined,
                    title: 'المريض',
                    value: note.patientName!,
                  ),

                if (note.doctorName != null)
                  _buildDetailRow(
                    context,
                    icon: Icons.person_pin,
                    title: 'الطبيب المسؤول',
                    value: note.doctorName!,
                  ),

                if (note.nurseName != null)
                  _buildDetailRow(
                    context,
                    icon: Icons.medical_services_outlined,
                    title: 'فريق التمريض',
                    value: note.nurseName!,
                  ),

                _buildDetailRow(
                  context,
                  icon: Icons.calendar_today,
                  title: 'تاريخ التسجيل',
                  value: formattedDate,
                ),

                _buildDetailRow(
                  context,
                  icon: Icons.warning_amber_rounded,
                  title: 'الخطورة',
                  value: note.severity.toUpperCase(),
                  valueColor: _getSeverityColor(note.severity),
                ),

                if (note.followUpDate != null)
                  _buildDetailRow(
                    context,
                    icon: Icons.schedule,
                    title: 'تاريخ المتابعة',
                    value: note.followUpDate!,
                  ),

                const Divider(height: 30, thickness: 1.5, color: AppColors.primary),

                Text(
                  'نص الملاحظة:',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  note.note,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.6,
                    color: primaryTextColor.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, {required IconData icon, required String title, required String value, Color? valueColor}) {

    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDarkMode ? AppColors.lightGrey.withOpacity(0.8) : AppColors.textDark.withOpacity(0.7);
    final Color primaryTextColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.primary, size: 24),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        color: titleColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 17,
                        color: valueColor ?? primaryTextColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        Divider(
            height: 1,
            thickness: 0.5,
            color: isDarkMode ? AppColors.lightGrey.withOpacity(0.2) : AppColors.grey.withOpacity(0.4)
        ),
      ],
    );
  }
}