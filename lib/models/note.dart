import 'package:cloud_firestore/cloud_firestore.dart';

class Note {
  final String noteId;
  final String patientId;
  final String patientName;
  final String note;
  final Timestamp createdAt;
  final String severity;
  final String? followUpDate;
  final String? doctorId;
  final String? doctorName;
  final String? nurseId;
  final String? nurseName;

  Note({
    required this.noteId,
    required this.patientId,
    required this.patientName,
    required this.note,
    required this.createdAt,
    required this.severity,
    this.followUpDate,
    this.doctorId,
    this.doctorName,
    this.nurseId,
    this.nurseName,
  });

  Note copyWith({
    String? noteId,
    String? patientId,
    String? patientName,
    String? note,
    Timestamp? createdAt,
    String? severity,
    String? followUpDate,
    String? doctorId,
    String? doctorName,
    String? nurseId,
    String? nurseName,
  }) {
    return Note(
      noteId: noteId ?? this.noteId,
      patientId: patientId ?? this.patientId,
      patientName: patientName ?? this.patientName,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      severity: severity ?? this.severity,
      followUpDate: followUpDate ?? this.followUpDate,
      doctorId: doctorId ?? this.doctorId,
      doctorName: doctorName ?? this.doctorName,
      nurseId: nurseId ?? this.nurseId,
      nurseName: nurseName ?? this.nurseName,
    );
  }


  Map<String, dynamic> toFirestore() {
    return {
      'noteId': noteId,
      'patientId': patientId,
      'patientName': patientName,
      'note': note,
      'createdAt': createdAt,
      'severity': severity,
      'followUpDate': followUpDate,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'nurseId': nurseId,
      'nurseName': nurseName,
    };
  }

  factory Note.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Note(
      noteId: data['noteId'] as String,
      patientId: data['patientId'] as String,
      patientName: data['patientName'] as String,
      note: data['note'] as String,
      createdAt: data['createdAt'] as Timestamp,
      severity: data['severity'] as String,
      followUpDate: data['followUpDate'] as String?,
      doctorId: data['doctorId'] as String?,
      doctorName: data['doctorName'] as String?,
      nurseId: data['nurseId'] as String?,
      nurseName: data['nurseName'] as String?,
    );
  }
}