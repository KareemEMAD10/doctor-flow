import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/nurse_log.dart';
import '../models/app_user.dart';
import '../services/nurse_log_service.dart';
import '../services/user_service.dart';
import '../services/locator.dart';
import 'dart:async';

class NurseLogViewModel extends ChangeNotifier {
  final NurseLogService _logService = locator<NurseLogService>();
  final UserService _userService = locator<UserService>();

  Map<String, AppUser> _patientsData = {};

  final _mergedLogsController = StreamController<List<NurseLog>>.broadcast();
  Stream<List<NurseLog>> get logsStream => _mergedLogsController.stream;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<void> _fetchAllPatientsData() async {
    try {
      final patientUsers = await _userService.getUsersByRole('patient').first;
      _patientsData = { for (var p in patientUsers) p.uid: p };
    } catch (e) {
      debugPrint('Error fetching patient data: $e');
    }
  }

  void fetchNurseLogs(String nurseId) async {
    if (_mergedLogsController.isClosed) return;
    if (_patientsData.isEmpty) {
      await _fetchAllPatientsData();
    }

    _logService.getNurseLogs(nurseId).listen((nurseLogs) {
      _mergedLogsController.add(nurseLogs);
    }).onError((error) {
      _mergedLogsController.addError(error);
    });
  }

  String getPatientDisplayInfo(String patientId) {
    final user = _patientsData[patientId];
    if (user != null) {
      String info = user.name;
      if (user.phoneNumber != null && user.phoneNumber!.isNotEmpty) {
        info += ' (${user.phoneNumber})';
      }
      return info;
    }
    return 'مريض غير معروف (ID: $patientId)';
  }


  Future<List<AppUser>> getAllPatientsForSelection() async {
    try {
      return await _userService.getUsersByRole('patient').first;
    } catch (e) {
      debugPrint('Error getting all patients for dropdown: $e');
      return [];
    }
  }

  Future<void> addNurseLog({
    required String nurseId,
    required String patientId,
    required String logText,
    required DateTime timestamp,
  }) async {
    _setLoading(true);
    try {
      final logTimestamp = Timestamp.fromDate(timestamp);

      final newLog = NurseLog(
        id: '',
        nurseId: nurseId,
        patientId: patientId,
        logText: logText,
        timestamp: logTimestamp,
      );

      await _logService.addLog(newLog);

    } catch (e) {
      debugPrint('Error adding nurse log: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteNurseLog(String logId) async {
    _setLoading(true);
    try {
      await _logService.deleteLog(logId);
    } catch (e) {
      debugPrint('Error deleting nurse log: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  @override
  void dispose() {
    _mergedLogsController.close();
    super.dispose();
  }
}