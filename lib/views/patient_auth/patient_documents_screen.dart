import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/document.dart';
import '../../utils/date_formatter.dart';
import '../../view_models/auth_vm.dart';
import '../../view_models/document_vm.dart';
import '../widgets/loader.dart';

class PatientDocumentsScreen extends StatelessWidget {
  const PatientDocumentsScreen({super.key});

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  IconData _getIconForType(String type) {
    switch (type.toLowerCase()) {
      case 'report':
        return Icons.insert_drive_file_rounded;
      case 'xray':
        return Icons.image_rounded;
      case 'lab_result':
        return Icons.science_rounded;
      default:
        return Icons.document_scanner_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authVM = Provider.of<AuthViewModel>(context, listen: false);
    final documentVm = Provider.of<DocumentViewModel>(context, listen: false);
    final patientId = authVM.currentUser!.uid;

    return StreamBuilder<List<Document>>(
      stream: documentVm.getPatientDocumentsStream(patientId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: Loader());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No medical documents found.'));
        }

        final documents = snapshot.data!;
        return ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: documents.length,
          itemBuilder: (context, index) {
            final doc = documents[index];
            return Card(
              elevation: 3,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: Icon(
                  _getIconForType(doc.type),
                  color: Theme.of(context).colorScheme.primary,
                  size: 30,
                ),
                title: Text(doc.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Type: ${doc.type}'),
                    Text('Uploaded: ${DateFormatter.formatDate(doc.uploadDate)}'),
                    Text('Doctor ID: ${doc.doctorId}', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.download_rounded, color: Colors.green),
                  onPressed: () => _launchUrl(doc.fileUrl),
                ),
                onTap: () => _launchUrl(doc.fileUrl),
              ),
            );
          },
        );
      },
    );
  }
}