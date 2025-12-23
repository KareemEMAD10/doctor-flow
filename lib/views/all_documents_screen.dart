import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../view_models/document_vm.dart';
import '../view_models/auth_vm.dart';
import '../models/document.dart';
import '../core/app_colors.dart';

class AllDocumentsScreen extends StatelessWidget {
  const AllDocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authVm = Provider.of<AuthViewModel>(context, listen: false);
    final user = authVm.currentUser!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الوثائق والسجلات'),
        actions: [
          if (user.role == 'doctor' || user.role == 'nurse')
            IconButton(
              icon: const Icon(Icons.cloud_upload, color: AppColors.textLight),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('انتقل لصفحة رفع وثيقة')),
                );
              },
            ),
        ],
      ),
      body: Consumer<DocumentViewModel>(
        builder: (context, docVm, child) {
          Stream<List<Document>> documentsStream;

          if (user.role == 'patient') {
            documentsStream = docVm.getDocumentsForPatient(user.uid);
          } else {
            documentsStream = docVm.getAllDocuments();
          }

          return StreamBuilder<List<Document>>(
            stream: documentsStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('خطأ في جلب الوثائق: ${snapshot.error}'));
              }
              final documents = snapshot.data ?? [];

              if (documents.isEmpty) {
                return const Center(child: Text('لا يوجد وثائق مسجلة حاليًا.'));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(10),
                itemCount: documents.length,
                itemBuilder: (context, index) {
                  final doc = documents[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      leading: Icon(
                        _getIconForType(doc.type),
                        color: AppColors.primaryDark,
                      ),
                      title: Text(doc.title),
                      subtitle: Text(
                        user.role != 'patient'
                            ? 'للمريض: ${doc.patientName}'
                            : 'تاريخ: ${doc.uploadDate}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.download, color: AppColors.secondary),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('بدء تحميل الملف...')),
                          );
                        },
                      ),
                      onTap: () {
                      },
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

  IconData _getIconForType(String type) {
    switch (type.toLowerCase()) {
      case 'x-ray':
        return Icons.scanner;
      case 'lab report':
        return Icons.science;
      case 'prescription':
        return Icons.receipt_long;
      default:
        return Icons.attach_file;
    }
  }
}