import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_user.dart';
import '../view_models/patient_details_vm.dart';
import '../views/widgets/nurse_log_widget.dart';

class PatientDetailsScreen extends StatelessWidget {
  final AppUser patient;

  const PatientDetailsScreen({required this.patient, super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final vm = PatientDetailsViewModel();
        vm.setPatient(patient);
        return vm;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(patient.name.toUpperCase()),
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPatientInfoCard(context),

              const SizedBox(height: 30),

              Text(
                'السجلات التمريضية',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const Divider(),

              const NurseLogWidget(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPatientInfoCard(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('البريد الإلكتروني: ${patient.email}'),
            const SizedBox(height: 8),
            Text('الدور: ${patient.role.toUpperCase()}'),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}