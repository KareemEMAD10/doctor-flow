import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/nurse_log.dart';

class NurseLogService {

  final CollectionReference _logsRef = FirebaseFirestore.instance.collection('nurse_logs');
  Future<void> addLog(NurseLog log) async {
    await _logsRef.add(log.toMap());
  }

  Stream<List<NurseLog>> getLogsForPatient(String patientId) {
    return _logsRef
        .where('patientId', isEqualTo: patientId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => NurseLog.fromFirestore(doc)).toList());
  }

  Stream<List<NurseLog>> getNurseLogs(String nurseId) {
    return _logsRef
        .where('nurseId', isEqualTo: nurseId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => NurseLog.fromFirestore(doc)).toList());
  }


  Future<void> deleteLog(String logId) async {
    try {
      await _logsRef.doc(logId).delete();
    } catch (e) {
      rethrow;
    }
  }


}