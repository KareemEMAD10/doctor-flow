import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/appointment.dart';
import '../../view_models/appointment_vm.dart';
import '../../view_models/auth_vm.dart';
import 'widgets/appointment_card_widget.dart';

class NurseAppointmentsScreen extends StatelessWidget {
  const NurseAppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthViewModel>(context).currentUser!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('مواعيدي التمريضية'),
      ),
      body: Consumer<AppointmentViewModel>(
        builder: (context, appointmentVm, child) {
          return StreamBuilder<List<Appointment>>(
            stream: appointmentVm.getNurseAppointments(user.uid),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('خطأ في جلب المواعيد: ${snapshot.error}'));
              }
              final appointments = snapshot.data ?? [];

              if (appointments.isEmpty) {
                return const Center(child: Text('لا يوجد مواعيد تمريضية مسجلة لك حاليًا.'));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(10),
                itemCount: appointments.length,
                itemBuilder: (context, index) {
                  final appointment = appointments[index];

                  return AppointmentCardWidget(
                    appointment: appointment,
                    role: 'nurse',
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