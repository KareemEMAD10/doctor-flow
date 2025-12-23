import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/appointment.dart';
import '../../view_models/appointment_vm.dart';
import '../../view_models/auth_vm.dart';
import '../../core/app_colors.dart';
import 'appointment_detail_screen.dart';

class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authVm = Provider.of<AuthViewModel>(context);
    final user = authVm.currentUser!;
    final role = user.role;
    final appointmentVm = Provider.of<AppointmentViewModel>(context, listen: false);


    Stream<List<Appointment>> appointmentStream;

    if (role == 'patient') {
      appointmentStream = appointmentVm.getPatientAppointments(user.uid);
    } else if (role == 'doctor') {
      appointmentStream = appointmentVm.getDoctorAppointments(user.uid);
    } else if (role == 'nurse') {
      appointmentStream = appointmentVm.getNurseAppointments(user.uid);
    } else {
      appointmentStream = appointmentVm.getAllAppointments();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('المواعيد'),
        actions: [
          if (role == 'patient')
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('انتقل لصفحة طلب موعد')),
                );
              },
            ),
        ],
      ),
      body: StreamBuilder<List<Appointment>>(
        stream: appointmentStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('خطأ في جلب المواعيد: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('لا يوجد مواعيد مسجلة حاليًا.'));
          }

          final appointments = snapshot.data!;
          return ListView.builder(
            itemCount: appointments.length,
            itemBuilder: (context, index) {
              final appointment = appointments[index];
              return AppointmentCard(appointment: appointment, role: role, appointmentVm: appointmentVm);
            },
          );
        },
      ),
    );
  }
}

class AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  final String role;
  final AppointmentViewModel appointmentVm;

  const AppointmentCard({
    super.key,
    required this.appointment,
    required this.role,
    required this.appointmentVm,
  });

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending': return AppColors.warning;
      case 'Confirmed': return AppColors.secondary;
      case 'Completed': return AppColors.primaryDark;
      case 'Cancelled': return AppColors.error;
      default: return AppColors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    String titleText;
    if (role == 'patient') {
      if (appointment.nurseName != null && appointment.nurseName!.isNotEmpty) {
        titleText = 'موعد مع م. ${appointment.nurseName}';
      } else {
        titleText = 'موعد مع د. ${appointment.doctorName}';
      }
    } else {
      titleText = 'موعد لـ ${appointment.patientName}';
    }


    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 15),
      child: ListTile(
        leading: Icon(
            Icons.schedule,
            color: _getStatusColor(appointment.status),
            size: 30
        ),
        title: Text(
            titleText,
            style: const TextStyle(fontWeight: FontWeight.bold)
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('التاريخ: ${appointment.date} @ ${appointment.time}'),
            Text('الحالة: ${appointment.status}', style: TextStyle(color: _getStatusColor(appointment.status))),
          ],
        ),

        trailing: (role == 'doctor' || role == 'nurse') && appointment.status == 'Pending'
            ? IconButton(
          icon: const Icon(Icons.check_circle, color: AppColors.secondary),
          onPressed: () {

            appointmentVm.updateAppointmentStatus(appointment.appointmentId, 'Confirmed');
          },
        )
            : null,
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AppointmentDetailScreen(
                appointment: appointment,
                userRole: role,
              ),
            ),
          );
        },
      ),
    );
  }
}