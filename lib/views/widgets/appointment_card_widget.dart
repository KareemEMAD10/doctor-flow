import 'package:flutter/material.dart';
import '../../models/appointment.dart';
import '../../view_models/appointment_vm.dart';
import '../../core/app_colors.dart';

class AppointmentCardWidget extends StatefulWidget {
  final Appointment appointment;
  final String role; // 'patient', 'doctor', 'admin', 'nurse'
  final AppointmentViewModel appointmentVm;

  const AppointmentCardWidget({
    super.key,
    required this.appointment,
    required this.role,
    required this.appointmentVm,
  });

  @override
  State<AppointmentCardWidget> createState() => _AppointmentCardWidgetState();
}

class _AppointmentCardWidgetState extends State<AppointmentCardWidget> {


  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppColors.warning;
      case 'confirmed':
        return AppColors.secondary;
      case 'suggested':
        return AppColors.info;
      case 'completed':
        return AppColors.primaryDark;
      case 'cancelled':
        return AppColors.error;
      default:
        return AppColors.grey;
    }
  }


  void _confirmAppointment() {
    widget.appointmentVm.updateAppointmentStatus(widget.appointment.appointmentId, 'Confirmed');
  }


  Future<void> _showSuggestDialog() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2027),
    );
    if (pickedDate == null) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (pickedTime == null) return;

    await widget.appointmentVm.suggestNewAppointmentTime(
      widget.appointment.appointmentId,
      pickedDate.toIso8601String().split('T')[0],
      pickedTime.format(context),
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إرسال اقتراح الموعد البديل.')),
      );
    }
  }


  void _cancelAppointment(BuildContext context) async {
    final bool shouldCancel = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إلغاء الموعد'),
        content: const Text('هل أنت متأكد من رغبتك في إلغاء هذا الموعد؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('تأكيد الإلغاء', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    ) ?? false;

    if (shouldCancel) {
      await widget.appointmentVm.updateAppointmentStatus(widget.appointment.appointmentId, 'Cancelled');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إلغاء الموعد.')),
        );
      }
    }
  }


  void _acceptSuggestion() {
    widget.appointmentVm.updateAppointmentStatus(widget.appointment.appointmentId, 'Confirmed');
  }

  void _rejectSuggestion() {
    _cancelAppointment(context);
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(widget.appointment.status);
    final status = widget.appointment.status.toLowerCase();

    final isPending = status == 'pending';
    final isSuggested = status == 'suggested';

    final titleText = widget.role == 'patient'
        ? 'موعد مع د. ${widget.appointment.doctorName}'
        : 'موعد لـ ${widget.appointment.patientName}';
    final suggestedText = (widget.appointment.suggestedDate != null && isSuggested)
        ? '\n(اقتراح بديل: ${widget.appointment.suggestedDate} @ ${widget.appointment.suggestedTime})'
        : '';

    Widget? trailingWidget;

    if (widget.role == 'doctor' && (isPending || isSuggested)) {
      trailingWidget = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit_calendar, color: AppColors.info),
            onPressed: _showSuggestDialog,
            tooltip: 'اقتراح موعد بديل',
          ),

          IconButton(
            icon: const Icon(Icons.check_circle, color: AppColors.secondary),
            onPressed: _confirmAppointment,
            tooltip: isSuggested ? 'تأكيد الاقتراح' : 'تأكيد الموعد مباشرة',
          ),


          IconButton(
            icon: const Icon(Icons.cancel, color: AppColors.error),
            onPressed: () => _cancelAppointment(context),
            tooltip: 'إلغاء الموعد',
          ),
        ],
      );
    }

    else if (widget.role == 'patient') {
      if (isPending) {

        trailingWidget = IconButton(
          icon: const Icon(Icons.close, color: AppColors.error),
          onPressed: () => _cancelAppointment(context),
          tooltip: 'إلغاء الموعد',
        );
      } else if (isSuggested) {

        trailingWidget = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.check_circle, color: AppColors.secondary),
              onPressed: _acceptSuggestion,
              tooltip: 'قبول الاقتراح',
            ),
            IconButton(
              icon: const Icon(Icons.cancel, color: AppColors.error),
              onPressed: _rejectSuggestion,
              tooltip: 'رفض الاقتراح',
            ),
          ],
        );
      }
    }


    final Color primaryTextColor = Theme.of(context).textTheme.titleMedium?.color ?? AppColors.textDark;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 15),
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        leading: Icon(
          Icons.schedule,
          color: statusColor,
          size: 30,
        ),
        title: Text(titleText, style: TextStyle(fontWeight: FontWeight.bold, color: primaryTextColor)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('التاريخ المطلوب: ${widget.appointment.date} @ ${widget.appointment.time}', style: TextStyle(color: primaryTextColor.withOpacity(0.8))),
            Padding(
              padding: const EdgeInsets.only(top: 4.0, bottom: 4.0),
              child: Text('الحالة: ${widget.appointment.status}$suggestedText',
                  style: TextStyle(color: statusColor, fontWeight: FontWeight.bold)),
            ),
            if (isSuggested && widget.role == 'patient')
              Text('يرجى الرد على الموعد البديل المقترح.', style: TextStyle(color: AppColors.info, fontWeight: FontWeight.w600)),
          ],
        ),
        trailing: trailingWidget,
        onTap: () {
        },
      ),
    );
  }
}