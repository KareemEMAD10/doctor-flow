import 'package:flutter/material.dart';
import '../models/appointment.dart';
import '../models/app_user.dart';
import '../services/appointment_service.dart';
import '../services/user_service.dart';
import '../services/locator.dart';
import 'package:flutter/foundation.dart';

class AppointmentViewModel with ChangeNotifier {
  final AppointmentService _appointmentService = locator<AppointmentService>();
  final UserService _userService = locator<UserService>();

  bool _isLoading = false;
  bool get isLoading => _isLoading;
  Stream<List<AppUser>>? _doctorsStream;
  Stream<List<AppUser>>? get doctorsStream => _doctorsStream;
  Stream<List<AppUser>>? _nursesStream;
  Stream<List<AppUser>>? get nursesStream => _nursesStream;

  void fetchDoctors() {
    if (_doctorsStream == null) {
      _doctorsStream = _userService.getDoctors();
      notifyListeners();
    }
  }

  void fetchNurses() {
    if (_nursesStream == null) {
      _nursesStream = _userService.getNurses();
      notifyListeners();
    }
  }

  Stream<List<Appointment>> getPatientAppointments(String patientId) {
    return _appointmentService.getAppointmentsByPatient(patientId);
  }

  Stream<List<Appointment>> getDoctorAppointments(String doctorId) {
    return _appointmentService.getAppointmentsByDoctor(doctorId);
  }

  Stream<List<Appointment>> getNurseAppointments(String nurseId) {
    return _appointmentService.getAppointmentsByNurse(nurseId);
  }

  Stream<List<Appointment>> getAllAppointments() {
    return _appointmentService.getAllAppointments();
  }

  Future<void> requestAppointment(Appointment appointment) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _appointmentService.addAppointment(appointment);
    } catch (e) {
      debugPrint("Error requesting appointment: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateAppointmentStatus(String appointmentId, String newStatus) async {
    try {
      await _appointmentService.updateAppointmentStatus(appointmentId, newStatus);
      notifyListeners();
    } catch (e) {
      debugPrint("Error updating appointment status: $e");
    }
  }

  Future<void> suggestNewAppointmentTime(String appointmentId, String newDate, String newTime) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _appointmentService.updateAppointmentData(
          appointmentId,
          {
            'suggestedDate': newDate,
            'suggestedTime': newTime,
            'status': 'Suggested',
          }
      );
    } catch (e) {
      debugPrint("Error suggesting new appointment time: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  Future<void> updateAppointmentData(String appointmentId, Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _appointmentService.updateAppointmentData(appointmentId, data);
    } catch (e) {
      debugPrint("Error updating appointment data: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> cancelAppointment(String appointmentId) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _appointmentService.updateAppointmentStatus(appointmentId, 'Cancelled');
    } catch (e) {
      debugPrint("Error cancelling appointment: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

}