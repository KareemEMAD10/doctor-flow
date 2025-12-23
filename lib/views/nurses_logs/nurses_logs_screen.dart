import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../view_models/nurse_log_vm.dart';
import '../../models/nurse_log.dart';
import '../widgets/loader.dart';
import 'add_nurse_log_screen.dart';

class NursesLogsScreen extends StatefulWidget {
  final String currentNurseId;

  const NursesLogsScreen({super.key, required this.currentNurseId});

  @override
  State<NursesLogsScreen> createState() => _NursesLogsScreenState();
}

class _NursesLogsScreenState extends State<NursesLogsScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = Provider.of<NurseLogViewModel>(context, listen: false);
      vm.fetchNurseLogs(widget.currentNurseId);
    });
  }

  void _showDeleteConfirmationDialog(BuildContext context, NurseLog log) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: Text('هل أنت متأكد أنك تريد حذف هذا السجل: "${log.logText}"؟'),
          actions: <Widget>[
            TextButton(
              child: const Text('إلغاء'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            TextButton(
              child: const Text('حذف', style: TextStyle(color: Colors.red)),
              onPressed: () async {
                Navigator.of(dialogContext).pop(); // إغلاق مربع الحوار

                final vm = Provider.of<NurseLogViewModel>(context, listen: false);
                try {
                  await vm.deleteNurseLog(log.id);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم حذف السجل بنجاح.')),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('فشل الحذف. يرجى المحاولة مرة أخرى.')),
                    );
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('سجلاتي التمريضية'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Colors.white),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AddNurseLogScreen(currentNurseId: widget.currentNurseId),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<NurseLogViewModel>(
        builder: (context, vm, child) {

          if (vm.logsStream == null) {
            return const Center(child: Loader());
          }

          return StreamBuilder<List<NurseLog>>(
            stream: vm.logsStream,
            builder: (context, snapshot) {

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: Loader());
              }

              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Text(
                      'حدث خطأ في تحميل السجلات: ${snapshot.error}. تأكد من إنشاء الفهرس (Index) المطلوب في Firestore.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              final logs = snapshot.data ?? [];

              if (logs.isEmpty) {
                return const Center(child: Text('لم تقم بإضافة أي سجلات بعد.'));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: logs.length,
                itemBuilder: (context, index) {
                  final log = logs[index];

                  final patientDisplayInfo = vm.getPatientDisplayInfo(log.patientId);


                  String formattedDate;
                  try {
                    formattedDate = DateFormat('yyyy/MM/dd - HH:mm').format(log.timestamp.toDate());
                  } catch (e) {
                    formattedDate = 'تاريخ غير صالح';
                  }

                  return Card(
                    margin: const EdgeInsets.only(bottom: 15),
                    elevation: 2,
                    child: ListTile(
                      title: Text(
                        log.logText,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text('المريض: $patientDisplayInfo - $formattedDate'),
                      onTap: () {
                      },
                      trailing: IconButton(
                        icon: Icon(Icons.delete, color: Colors.red.shade400),
                        onPressed: () => _showDeleteConfirmationDialog(context, log),
                      ),
                    ),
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