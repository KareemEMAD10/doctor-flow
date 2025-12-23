import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/appointment.dart';
import '../../core/app_colors.dart';
import '../../view_models/appointment_vm.dart';

class AppointmentDetailScreen extends StatelessWidget {
  final Appointment appointment;
  final String userRole;

  const AppointmentDetailScreen({
    super.key,
    required this.appointment,
    required this.userRole,
  });

  String _getProviderName() {
    return appointment.doctorName ?? appointment.nurseName ?? 'لم يتم التعيين';
  }

  String _getProviderRole() {
    if (appointment.doctorId != null && appointment.doctorName != null) {
      return 'الطبيب';
    }
    if (appointment.nurseId != null && appointment.nurseName != null) {
      return 'الممرض';
    }
    return 'غير محدد';
  }


  @override
  Widget build(BuildContext context) {
    final Color primaryTextColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.white;

    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل الموعد'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusHeader(appointment.status),
            const SizedBox(height: 20),

            _buildDetailCard(
              title: 'الطرفان الرئيسيان',
              details: [
                _buildDetailRow(
                  context,
                  icon: Icons.person_outline,
                  title: 'اسم المريض',
                  value: appointment.patientName,
                ),
                _buildDetailRow(
                  context,
                  icon: (appointment.doctorId != null) ? Icons.local_hospital_outlined : Icons.person_add_alt_1,
                  title: _getProviderRole(),
                  value: _getProviderName(),
                  color: AppColors.secondary,
                ),
              ],
            ),

            _buildDetailCard(
              title: 'تاريخ ووقت الموعد',
              details: [
                _buildDetailRow(
                  context,
                  icon: Icons.calendar_today,
                  title: 'التاريخ الأصلي',
                  value: appointment.date,
                ),
                _buildDetailRow(
                  context,
                  icon: Icons.access_time,
                  title: 'الوقت الأصلي',
                  value: appointment.time,
                ),
              ],
            ),

            _buildReasonSection(context, appointment.reason),

            if (appointment.suggestedDate != null && appointment.suggestedTime != null)
              _buildSuggestedAppointment(context),

            const SizedBox(height: 30),

            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusHeader(String status) {
    Color color;
    String statusText;

    switch (status) {
      case 'Pending':
        color = AppColors.warning;
        statusText = 'بانتظار التأكيد';
        break;
      case 'Confirmed':
        color = AppColors.secondary;
        statusText = 'تم التأكيد';
        break;
      case 'Completed':
        color = AppColors.primaryDark;
        statusText = 'مكتمل';
        break;
      case 'Cancelled':
        color = AppColors.error;
        statusText = 'ملغي';
        break;
      case 'Suggested':
        color = AppColors.secondary.withOpacity(0.7);
        statusText = 'مقترح موعد بديل';
        break;
      default:
        color = AppColors.grey;
        statusText = 'غير معروف';
    }

    return Center(
      child: Column(
        children: [
          Icon(Icons.info_outline, size: 50, color: color),
          const SizedBox(height: 8),
          Text(
            statusText,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCard({required String title, required List<Widget> details}) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const Divider(color: AppColors.grey),
            ...details,
          ],
        ),
      ),
    );
  }


  Widget _buildDetailRow(
      BuildContext context,
          {
        required IconData icon,
        required String title,
        required String value,
        Color color = AppColors.primaryDark,
      }) {

    final Color primaryTextColor = Theme.of(context).textTheme.bodyLarge?.color ?? AppColors.textDark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: primaryTextColor.withOpacity(0.8),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: primaryTextColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReasonSection(BuildContext context, String reason) {
    final Color primaryTextColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.white;

    return _buildDetailCard(
      title: 'سبب الزيارة',
      details: [
        Text(
          reason.isNotEmpty ? reason : 'لم يتم تحديد سبب مفصل.',
          style: TextStyle(
            fontSize: 16,
            color: primaryTextColor.withOpacity(0.9),
          ),
        ),
      ],
    );
  }


  Widget _buildSuggestedAppointment(BuildContext context) {
    final appointmentVm = Provider.of<AppointmentViewModel>(context, listen: false);

    return _buildDetailCard(
      title: 'موعد بديل مقترح',
      details: [
        _buildDetailRow(
          context,
          icon: Icons.event_available,
          title: 'التاريخ المقترح',
          value: appointment.suggestedDate!,
          color: AppColors.secondary,
        ),
        _buildDetailRow(
          context,
          icon: Icons.schedule_outlined,
          title: 'الوقت المقترح',
          value: appointment.suggestedTime!,
          color: AppColors.secondary,
        ),
        if (userRole == 'patient' && appointment.status == 'Suggested')
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Center(
              child: ElevatedButton(
                onPressed: () async {
                  await appointmentVm.updateAppointmentData(
                      appointment.appointmentId,
                      {
                        'date': appointment.suggestedDate,
                        'time': appointment.suggestedTime,
                        'suggestedDate': null,
                        'suggestedTime': null,
                        'status': 'Confirmed',
                      }
                  );
                  if (context.mounted) Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تأكيد الموعد المقترح بنجاح.')));
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondary),
                child: const Text('تأكيد الموعد المقترح', style: TextStyle(color: Colors.white)),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final appointmentVm = Provider.of<AppointmentViewModel>(context, listen: false);
    List<Widget> buttons = [];
    bool isStaff = (userRole == 'doctor' || userRole == 'nurse');

    if (isStaff && appointment.status == 'Pending') {
      buttons.add(
        ElevatedButton.icon(
          onPressed: () async {
            await appointmentVm.updateAppointmentStatus(appointment.appointmentId, 'Confirmed');
            if (context.mounted) Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تأكيد الموعد بنجاح.')));
          },
          icon: const Icon(Icons.check_circle, color: Colors.white),
          label: const Text('تأكيد الموعد', style: TextStyle(color: Colors.white)),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondary),
        ),
      );
      buttons.add(
        OutlinedButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('انتقل لصفحة اقتراح موعد بديل (مؤقت).')));
          },
          icon: const Icon(Icons.history),
          label: const Text('اقتراح بديل'),
        ),
      );
    }

    if (isStaff || (userRole == 'patient' && appointment.status != 'Confirmed' && appointment.status != 'Completed')) {
      buttons.add(
        OutlinedButton.icon(
          onPressed: () async {
            await appointmentVm.cancelAppointment(appointment.appointmentId);
            if (context.mounted) Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إلغاء الموعد.')));
          },
          icon: const Icon(Icons.cancel),
          label: const Text('إلغاء الموعد'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.error,
            side: const BorderSide(color: AppColors.error),
          ),
        ),
      );
    }

    if (isStaff && appointment.status != 'Completed' && appointment.status != 'Cancelled') {
      buttons.add(
        ElevatedButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('انتقل لصفحة تعديل الموعد (مؤقت).')));
          },
          icon: const Icon(Icons.edit, color: Colors.white),
          label: const Text('تعديل الموعد', style: TextStyle(color: Colors.white)),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
        ),
      );
    }

    if (buttons.isEmpty) {
      return const SizedBox.shrink();
    }

    return Center(
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: buttons,
      ),
    );
  }
}