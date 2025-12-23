import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/document.dart';

class DocumentService {
  final CollectionReference _documentsCollection =
  FirebaseFirestore.instance.collection('documents');

  Stream<List<Document>> getDocumentsStream(String patientId) {
    return _documentsCollection
        .where('patient_id', isEqualTo: patientId)
        .orderBy('start_date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Document.fromFirestore(doc)).toList();
    });
  }

  Stream<List<Document>> getAllDocumentsStream() {
    return _documentsCollection
        .orderBy('upload_date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Document.fromFirestore(doc)).toList();
    });
  }

  Future<void> addDocument(Map<String, dynamic> data) {
    return _documentsCollection.add(data);
  }
}