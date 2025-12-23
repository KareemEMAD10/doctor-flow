import 'package:cloud_firestore/cloud_firestore.dart';

class Treatment {
  final String treatmentId;
  final String patientId;
  final String doctorId;
  final String nurseId;
  final String title;
  final String description;
  final Timestamp startDate;
  final Timestamp endDate;
  final String status;

  Treatment({
    required this.treatmentId,
    required this.patientId,
    required this.doctorId,
    required this.nurseId,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.status,
  });

  factory Treatment.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Treatment(
      treatmentId: doc.id,
      patientId: data['patientId'] ?? '',
      doctorId: data['doctorId'] ?? '',
      nurseId: data['nurseId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      startDate: data['startDate'] ?? Timestamp.now(),
      endDate: data['endDate'] ?? Timestamp.now(),
      status: data['status'] ?? 'active',
    );
  }


  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'doctorId': doctorId,
      'nurseId': nurseId,
      'title': title,
      'description': description,
      'startDate': startDate,
      'endDate': endDate,
      'status': status,
    };
  }


  Treatment copyWith({
    String? treatmentId,
    String? patientId,
    String? doctorId,
    String? nurseId,
    String? title,
    String? description,
    Timestamp? startDate,
    Timestamp? endDate,
    String? status,
  }) {
    return Treatment(
      treatmentId: treatmentId ?? this.treatmentId,
      patientId: patientId ?? this.patientId,
      doctorId: doctorId ?? this.doctorId,
      nurseId: nurseId ?? this.nurseId,
      title: title ?? this.title,
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
    );
  }
}