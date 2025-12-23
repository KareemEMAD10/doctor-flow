import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/treatment.dart';

class TreatmentService {
  final CollectionReference<Treatment> _treatmentsRef =
  FirebaseFirestore.instance.collection('treatments').withConverter<Treatment>(
    fromFirestore: (snapshot, _) => Treatment.fromFirestore(snapshot),
    toFirestore: (treatment, _) => treatment.toMap(),
  );

  Future<void> addTreatment(Treatment treatment) async {
    final docRef = _treatmentsRef.doc();
    final newTreatment = treatment.copyWith(treatmentId: docRef.id);
    await docRef.set(newTreatment);
  }

  Future<void> updateTreatment(String id, Map<String, dynamic> updates) async {
    await _treatmentsRef.doc(id).update(updates);
  }

  Future<void> deleteTreatment(String treatmentId) async {
    await _treatmentsRef.doc(treatmentId).delete();
  }

  Stream<List<Treatment>> getPatientTreatments(String patientId) {
    return _treatmentsRef
        .where('patientId', isEqualTo: patientId)
        .orderBy('startDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  Stream<List<Treatment>> getCreatorTreatments(String creatorId, String role) {
    String fieldToFilterBy;

    if (role == 'doctor') {
      fieldToFilterBy = 'doctorId';
    } else if (role == 'nurse') {
      fieldToFilterBy = 'nurseId';
    } else {
      return const Stream.empty();
    }

    return _treatmentsRef
        .where(fieldToFilterBy, isEqualTo: creatorId)
        .orderBy('startDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }
}