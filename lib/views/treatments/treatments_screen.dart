import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../view_models/treatment_vm.dart';
import '../../view_models/auth_vm.dart';
import '../../models/treatment.dart';
import '../../models/app_user.dart';
import '../../core/app_colors.dart';
import '../../services/locator.dart';
import '../../services/user_service.dart';
import 'manage_treatment_screen.dart';

class TreatmentsScreen extends StatelessWidget {
  const TreatmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authVm = Provider.of<AuthViewModel>(context, listen: false);
    final user = authVm.currentUser;

    if (user == null) {
      return const Center(child: Text('الرجاء تسجيل الدخول لعرض خطط العلاج.'));
    }

    return ChangeNotifierProvider(
      create: (_) => TreatmentViewModel(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('خطط العلاج'),
        ),

        floatingActionButton: user.role == 'doctor' || user.role == 'nurse'
            ? FloatingActionButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (ctx) => const ManageTreatmentScreen(),
              ),
            );
          },
          child: const Icon(Icons.add),
        )
            : null,
        body: Consumer<TreatmentViewModel>(
          builder: (context, vm, child) {
            return StreamBuilder<List<Treatment>>(
              stream: vm.getTreatmentsStream(user.uid, user.role),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('خطأ في جلب العلاجات: ${snapshot.error}'));
                }
                final treatments = snapshot.data ?? [];
                if (treatments.isEmpty) {
                  return Center(
                      child: Text(user.role == 'patient'
                          ? 'لا يوجد خطط علاج مُخصصة لك حاليًا.'
                          : 'لا يوجد خطط علاج مسجلة حاليًا.')
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: treatments.length,
                  itemBuilder: (context, index) {
                    final treatment = treatments[index];
                    return _TreatmentCard(treatment: treatment, vm: vm, userRole: user.role);
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _TreatmentCard extends StatelessWidget {
  final Treatment treatment;
  final TreatmentViewModel vm;
  final String userRole;

  final UserService _userService = locator<UserService>();

  _TreatmentCard({
    super.key,
    required this.treatment,
    required this.vm,
    required this.userRole,
  });

  Color _getStatusColor(String status) {
    return status == 'completed' ? AppColors.secondary : AppColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    final formattedStart = DateFormat('yyyy-MM-dd').format(treatment.startDate.toDate());
    final formattedEnd = DateFormat('yyyy-MM-dd').format(treatment.endDate.toDate());
    final isStaff = userRole == 'doctor' || userRole == 'nurse';
    final Color primaryTextColor = Theme.of(context).textTheme.titleMedium?.color ?? AppColors.textDark;


    return Card(
      elevation: 5,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        leading: Icon(Icons.healing, color: _getStatusColor(treatment.status), size: 30),
        title: Text(treatment.title, style: TextStyle(fontWeight: FontWeight.bold, color: primaryTextColor)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isStaff)
              FutureBuilder<AppUser?>(
                future: _userService.getUser(treatment.patientId),
                builder: (ctx, userSnapshot) {
                  if (userSnapshot.connectionState == ConnectionState.waiting) {
                    return Text('جلب بيانات المريض...', style: TextStyle(color: primaryTextColor.withOpacity(0.7)));
                  }
                  if (userSnapshot.hasError) {
                    return Text('خطأ في جلب بيانات المريض', style: TextStyle(color: AppColors.error));
                  }
                  if (userSnapshot.data != null) {
                    final patient = userSnapshot.data!;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4.0, top: 4.0),
                      child: Text(
                        'المريض: ${patient.name} (${patient.phoneNumber ?? 'لا يوجد رقم'})',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: primaryTextColor
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),


            Text(treatment.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: primaryTextColor.withOpacity(0.8))),
            const SizedBox(height: 4),
            Text('من: $formattedStart إلى: $formattedEnd', style: TextStyle(color: primaryTextColor.withOpacity(0.7))),
            Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Text('الحالة: ${treatment.status.toUpperCase()}', style: TextStyle(color: _getStatusColor(treatment.status), fontWeight: FontWeight.bold)),
            ),
          ],
        ),

        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (ctx) => ManageTreatmentScreen(treatment: treatment),
            ),
          );
        },

        trailing: treatment.status == 'active' && isStaff
            ? IconButton(
          icon: const Icon(Icons.check_circle_outline, color: AppColors.secondary),
          onPressed: () {
            vm.updateTreatmentStatus(treatment.treatmentId, 'completed');
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('تم وضع علامة "مكتمل" على خطة العلاج.')),
            );
          },
        )
            : null,
      ),
    );
  }
}