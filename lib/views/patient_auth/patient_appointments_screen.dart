import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/appointment.dart';
import '../../view_models/appointment_vm.dart';
import '../../view_models/auth_vm.dart';
import '../../core/app_colors.dart';
import '../widgets/appointment_card_widget.dart';
import 'patient_request_appointment_screen.dart';

class PatientAppointmentsScreen extends StatelessWidget {
  const PatientAppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUserId = Provider.of<AuthViewModel>(context).currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('مواعيدي'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: AppColors.textLight),
            onPressed: () {

              Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => const PatientRequestAppointmentScreen(),
              ));
            },
          ),
        ],
      ),
      body: Consumer<AppointmentViewModel>(
        builder: (context, appointmentVm, child) {
          return StreamBuilder<List<Appointment>>(

            stream: appointmentVm.getPatientAppointments(currentUserId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('خطأ في جلب المواعيد: ${snapshot.error}'));
              }
              final appointments = snapshot.data ?? [];

              if (appointments.isEmpty) {
                return const Center(child: Text('لم تطلب أي مواعيد بعد.'));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(10),
                itemCount: appointments.length,
                itemBuilder: (context, index) {
                  final appointment = appointments[index];
                  return AppointmentCardWidget(
                    appointment: appointment,
                    role: 'patient',
                    appointmentVm: appointmentVm,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}