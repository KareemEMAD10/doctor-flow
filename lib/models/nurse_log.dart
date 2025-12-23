import 'package:cloud_firestore/cloud_firestore.dart';

class NurseLog {
  final String id;
  final String patientId;
  final String nurseId;
  final String logText;
  final Timestamp timestamp;

  NurseLog({
    required this.id,
    required this.patientId,
    required this.nurseId,
    required this.logText,
    required this.timestamp,
  });


  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'nurseId': nurseId,
      'logText': logText,
      'timestamp': timestamp,
    };
  }

  factory NurseLog.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NurseLog(
      id: doc.id,
      patientId: data['patientId'] ?? '',
      nurseId: data['nurseId'] ?? '',
      logText: data['logText'] ?? 'No log content',
      timestamp: data['timestamp'] ?? Timestamp.now(),
    );
  }
}