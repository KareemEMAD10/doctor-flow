import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../services/user_service.dart';
import '../../core/app_colors.dart';
import '../views/notes/add_notes_screen.dart';


class PatientsListScreen extends StatelessWidget {
  const PatientsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userService = UserService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('قائمة المرضى'),
      ),
      body: StreamBuilder<List<AppUser>>(
        stream: userService.getUsersByRole('patient'),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('لا يوجد مرضى مسجلين.'));
          }

          final patients = snapshot.data!;
          return ListView.builder(
            itemCount: patients.length,
            itemBuilder: (context, index) {
              final patient = patients[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 15),
                child: ListTile(
                  leading: const Icon(Icons.person_outline, color: AppColors.patientRole, size: 30),
                  title: Text(patient.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(patient.email),
                  trailing: IconButton(
                    icon: const Icon(Icons.add_comment, color: AppColors.doctorRole),
                    onPressed: () {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => AddNotesScreen(
                          patientId: patient.uid,
                          patientName: patient.name,
                        ),
                      ));
                    },
                  ),
                  onTap: () {
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}