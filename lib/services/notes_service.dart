import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/note.dart';

class NotesService {

  final CollectionReference<Note> _notesCollection =
  FirebaseFirestore.instance.collection('notes').withConverter<Note>(
    fromFirestore: (snapshot, _) => Note.fromFirestore(snapshot),
    toFirestore: (note, _) => note.toFirestore(),
  );

  Stream<List<Note>> getNotesByPatientId(String patientId) {
    return _notesCollection
        .where('patientId', isEqualTo: patientId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  Stream<List<Note>> getNotesByCreator(String creatorId, String role) {
    String fieldToFilterBy;

    if (role == 'doctor') {
      fieldToFilterBy = 'doctorId';
    } else if (role == 'nurse') {
      fieldToFilterBy = 'nurseId';
    } else {
      return const Stream.empty();
    }

    return _notesCollection
        .where(fieldToFilterBy, isEqualTo: creatorId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  Future<void> addNote(Note note) async {
    final docRef = _notesCollection.doc();
    final newNote = note.copyWith(noteId: docRef.id);
    await docRef.set(newNote);
  }

  Future<void> deleteNote(String noteId) async {
    await _notesCollection.doc(noteId).delete();
  }
}