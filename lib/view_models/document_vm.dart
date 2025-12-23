import 'package:flutter/material.dart';
import '../models/document.dart';
import '../services/document_service.dart';

class DocumentViewModel with ChangeNotifier {
  final DocumentService _documentService = DocumentService();

  Stream<List<Document>> getPatientDocumentsStream(String patientId) {
    return _documentService.getDocumentsStream(patientId);
  }
  Stream<List<Document>> getAllDocuments() {
    return _documentService.getAllDocumentsStream();
  }

  Stream<List<Document>> getDocumentsForPatient(String patientId) {
    return _documentService.getDocumentsStream(patientId);
  }

  Future<String?> addNewDocument({
    required String patientId,
    required String doctorId,
    required String title,
    required String fileUrl,
    required String type,
  }) async {
    try {
      await _documentService.addDocument({
        'patient_id': patientId,
        'doctor_id': doctorId,
        'title': title,
        'file_url': fileUrl,
        'type': type,
        'upload_date': DateTime.now(),
      });
      return null;
    } catch (e) {
      return 'فشل إضافة المستند: $e';
    }
  }
}