
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/treatment.dart';
import '../services/treatment_service.dart';
import '../models/app_user.dart';

class TreatmentViewModel with ChangeNotifier {
final TreatmentService _service = TreatmentService();

Stream<List<Treatment>> getTreatmentsStream(String userId, String role) {
if (role == 'doctor' || role == 'nurse') {
return _service.getCreatorTreatments(userId, role);
} else {
return _service.getPatientTreatments(userId);
}
}

Stream<List<AppUser>>? getPatientsStream() {
return FirebaseFirestore.instance.collection('users')
    .where('role', isEqualTo: 'patient')
    .snapshots()
    .map((snapshot) {
return snapshot.docs.map((doc) {
return AppUser.fromFirestore(doc);

}).toList();
});
}


Future<void> addTreatment({
required String patientId,
required String creatorId,
required String creatorRole,
required String title,
required String description,
required DateTime endDate,
}) async {
final treatment = Treatment(
treatmentId: '',
patientId: patientId,
doctorId: creatorRole == 'doctor' ? creatorId : '',
nurseId: creatorRole == 'nurse' ? creatorId : '',
title: title,
description: description,
startDate: Timestamp.now(),
endDate: Timestamp.fromDate(endDate),
status: 'active',
);
await _service.addTreatment(treatment);
}

Future<void> updateTreatment({
required String treatmentId,
required String title,
required String description,
required DateTime endDate,
}) async {
await _service.updateTreatment(treatmentId, {
'title': title,
'description': description,
'endDate': Timestamp.fromDate(endDate),
});
notifyListeners();
}

Future<void> updateTreatmentStatus(String treatmentId, String status) async {
await _service.updateTreatment(treatmentId, {'status': status});
}

Future<void> deleteTreatment(String treatmentId) async {
await _service.deleteTreatment(treatmentId);
notifyListeners();
}
}