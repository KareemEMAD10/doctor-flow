import 'package:cloud_firestore/cloud_firestore.dart';

class Document {
  final String id;
  final String patientId;
  final String doctorId;
  final String title;
  final String description;
  final Timestamp startDate;
  final Timestamp endDate;
  final String status;
  final String type;
  final String fileUrl;
  final Timestamp uploadDate;
  final String? patientName;

  Document({
    required this.id, required this.patientId, required this.doctorId,
    required this.title, required this.description,
    required this.startDate, required this.endDate, required this.status,
    required this.type, required this.fileUrl, required this.uploadDate,
    this.patientName,
  });

  factory Document.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Document(
      id: doc.id,
      patientId: data['patient_id'] as String? ?? '',
      doctorId: data['doctor_id'] as String? ?? '',
      title: data['title'] as String? ?? 'N/A',
      description: data['description'] as String? ?? '',
      startDate: data['start_date'] as Timestamp? ?? Timestamp.now(),
      endDate: data['end_date'] as Timestamp? ?? Timestamp.now(),
      status: data['status'] as String? ?? 'active',
      type: data['type'] as String? ?? 'report',
      fileUrl: data['file_url'] as String? ?? '',
      uploadDate: data['upload_date'] as Timestamp? ?? Timestamp.now(),
      patientName: data['patient_name'] as String?,
    );
  }
}