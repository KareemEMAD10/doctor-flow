import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/appointment.dart';

class AppointmentService {
  final CollectionReference _appointmentsCollection = FirebaseFirestore.instance.collection('appointments');


  Stream<List<Appointment>> getAllAppointments() {
    return _appointmentsCollection
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Appointment.fromFirestore(doc as DocumentSnapshot<Map<String, dynamic>>)).toList();
    });
  }


  Stream<List<Appointment>> getAppointmentsByPatient(String patientId) {
    return _appointmentsCollection
        .where('patientId', isEqualTo: patientId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Appointment.fromFirestore(doc as DocumentSnapshot<Map<String, dynamic>>)).toList();
    });
  }


  Stream<List<Appointment>> getAppointmentsByDoctor(String doctorId) {
    return _appointmentsCollection
        .where('doctorId', isEqualTo: doctorId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Appointment.fromFirestore(doc as DocumentSnapshot<Map<String, dynamic>>)).toList();
    });
  }


  Stream<List<Appointment>> getAppointmentsByNurse(String nurseId) {
    return _appointmentsCollection
        .where('nurseId', isEqualTo: nurseId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Appointment.fromFirestore(doc as DocumentSnapshot<Map<String, dynamic>>)).toList();
    });
  }


  Future<void> addAppointment(Appointment appointment) async {
    await _appointmentsCollection.add(appointment.toMap());
  }

  Future<void> updateAppointmentStatus(String appointmentId, String newStatus) async {
    await _appointmentsCollection.doc(appointmentId).update({'status': newStatus});
  }

  Future<void> updateAppointmentData(String appointmentId, Map<String, dynamic> data) async {
    try {
      await _appointmentsCollection.doc(appointmentId).update(data);
    } catch (e) {
      debugPrint('Error updating appointment data $appointmentId: $e');
      rethrow;
    }
  }
}