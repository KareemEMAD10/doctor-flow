// lib/views/widgets/nurse_log_widget.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../view_models/patient_details_vm.dart';
import '../../views/widgets/loader.dart';
import 'package:doctor_flow/models/nurse_log.dart';
import '../../core/app_colors.dart';

class NurseLogWidget extends StatefulWidget {
  const NurseLogWidget({super.key});

  @override
  State<NurseLogWidget> createState() => _NurseLogWidgetState();
}

class _NurseLogWidgetState extends State<NurseLogWidget> {
  final TextEditingController _logController = TextEditingController();

  @override
  void dispose() {
    _logController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    const String currentNurseId = 'CURRENT_NURSE_ID_PLACEHOLDER';

    final vm = Provider.of<PatientDetailsViewModel>(context);

    return Column(
      children: [

        _buildAddLogInterface(vm, currentNurseId),

        const SizedBox(height: 20),


        _buildLogList(vm),
      ],
    );
  }

  Widget _buildAddLogInterface(PatientDetailsViewModel vm, String nurseId) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        TextFormField(
          controller: _logController,
          maxLines: 4,
          decoration: InputDecoration(
            labelText: 'إضافة ملاحظة تمريضية جديدة',
            hintText: 'اكتب تفاصيل حالة المريض...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            fillColor: Theme.of(context).inputDecorationTheme.fillColor,
            filled: true,
          ),
        ),
        const SizedBox(height: 10),
        vm.isAddingLog
            ? const Loader()
            : ElevatedButton.icon(
          icon: const Icon(Icons.send, color: AppColors.textLight),
          label: const Text('إضافة السجل', style: TextStyle(color: AppColors.textLight)),
          onPressed: () async {
            if (_logController.text.trim().isNotEmpty) {
              await vm.addNurseLog(nurseId, _logController.text);
              _logController.clear();
            }
          },
        ),
      ],
    );
  }

  Widget _buildLogList(PatientDetailsViewModel vm) {
    if (vm.logsStream == null) {
      return const Center(child: Text('جاري تحميل سجلات المريض...'));
    }

    return StreamBuilder<List<NurseLog>>(
      stream: vm.logsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: Loader());
        }

        if (snapshot.hasError) {
          return Center(child: Text('حدث خطأ في تحميل السجلات: ${snapshot.error}', style: const TextStyle(color: AppColors.error)));
        }

        final logs = snapshot.data ?? [];
        final Color primaryTextColor = Theme.of(context).textTheme.titleMedium?.color ?? AppColors.textDark;

        if (logs.isEmpty) {
          return const Center(child: Text('لا يوجد سجلات تمريضية لهذا المريض حتى الآن.'));
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: logs.length,
          itemBuilder: (context, index) {
            final log = logs[index];
            final formattedDate = DateFormat('yyyy-MM-dd HH:mm').format(log.timestamp.toDate());

            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              child: ListTile(
                leading: const Icon(Icons.note_alt, color: AppColors.teal),
                title: Text(log.logText, style: TextStyle(color: primaryTextColor, fontWeight: FontWeight.w600)),
                subtitle: Text('بواسطة الممرض ${log.nurseId} في $formattedDate', style: TextStyle(color: primaryTextColor.withOpacity(0.7))),
              ),
            );
          },
        );
      },
    );
  }
}