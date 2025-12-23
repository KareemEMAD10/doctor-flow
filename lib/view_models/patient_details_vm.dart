import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';
import '../models/nurse_log.dart';
import '../services/nurse_log_service.dart';
import '../services/locator.dart';


class PatientDetailsViewModel extends ChangeNotifier {

  final NurseLogService _logService = locator<NurseLogService>();

  AppUser? _patient;
  AppUser? get patient => _patient;
  Stream<List<NurseLog>>? _logsStream;
  Stream<List<NurseLog>>? get logsStream => _logsStream;
  bool _isAddingLog = false;
  bool get isAddingLog => _isAddingLog;

  void setPatient(AppUser user) {
    _patient = user;
    _logsStream = _logService.getLogsForPatient(user.uid);
    notifyListeners();
  }

  Future<void> addNurseLog(String nurseId, String logText) async {
    if (_patient == null || logText.trim().isEmpty) return;

    _isAddingLog = true;
    notifyListeners();

    try {
      final newLog = NurseLog(
        id: '',
        patientId: _patient!.uid,
        nurseId: nurseId,
        logText: logText.trim(),
        timestamp: Timestamp.now(),
      );

      await _logService.addLog(newLog);

    } catch (e) {
      debugPrint('Error adding nurse log: $e');
    } finally {
      _isAddingLog = false;
      notifyListeners();
    }
  }
}