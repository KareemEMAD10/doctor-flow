import 'package:cloud_firestore/cloud_firestore.dart';

class Appointment {
  final String appointmentId;
  final String patientId;
  final String patientName;
  final String? doctorId;
  final String? doctorName;
  final String? nurseId;
  final String? nurseName;
  final String reason;
  final String date;
  final String time;
  final String status;
  final String? suggestedDate;
  final String? suggestedTime;
  final Timestamp createdAt;

  Appointment({
    required this.appointmentId,
    required this.patientId,
    required this.patientName,
    this.doctorId,
    this.doctorName,
    required this.reason,
    required this.date,
    required this.time,
    required this.status,
    this.suggestedDate,
    this.suggestedTime,
    required this.createdAt,
    this.nurseId,
    this.nurseName,
  });

  // FROM FIRESTORE

  factory Appointment.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return Appointment(
      appointmentId: doc.id,
      patientId: data['patientId'] ?? '',
      patientName: data['patientName'] ?? 'N/A',
      doctorId: data['doctorId'] as String?,
      doctorName: data['doctorName'] as String?,
      nurseId: data['nurseId'] as String?,
      nurseName: data['nurseName'] as String?,
      reason: data['reason'] ?? '',
      date: data['date'] ?? '',
      time: data['time'] ?? '',
      status: data['status'] ?? 'Pending',
      suggestedDate: data['suggestedDate'] as String?,
      suggestedTime: data['suggestedTime'] as String?,
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }

  // TO MAP

  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'patientName': patientName,

      'doctorId': doctorId,
      'doctorName': doctorName,

      'nurseId': nurseId,
      'nurseName': nurseName,

      'reason': reason,
      'date': date,
      'time': time,
      'status': status,

      if (suggestedDate != null) 'suggestedDate': suggestedDate,
      if (suggestedTime != null) 'suggestedTime': suggestedTime,

      'createdAt': createdAt,
    };
  }
}