// lib/view_models/notes_vm.dart (الكود النهائي)

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/note.dart';
import '../services/notes_service.dart';
import '../services/locator.dart';
import '../services/auth_service.dart';

class NotesViewModel extends ChangeNotifier {

  final NotesService _notesService = locator<NotesService>();
  final AuthService _authService = locator<AuthService>();

  Stream<List<Note>>? _notesStream;
  Stream<List<Note>>? get notesStream => _notesStream;
  List<Note> _notes = [];
  List<Note> get notes => _notes;


  NotesViewModel();

  void fetchUserNotes(String userId, String userRole) {
    if (_notesStream != null) return;

    if (userRole == 'patient') {
      _notesStream = _notesService.getNotesByPatientId(userId);
    } else if (userRole == 'doctor' || userRole == 'nurse') {
      _notesStream = _notesService.getNotesByCreator(userId, userRole);
    } else {
      _notesStream = const Stream.empty();
    }

    notifyListeners();
  }

  Future<void> addNote({
    required String patientId,
    required String patientName,
    required String note,
    required String severity,
    required String creatorId,
    required String creatorName,
    required String creatorRole,
    String? followUpDate,
  }) async {
    final newNote = Note(
      noteId: '',
      doctorId: creatorRole == 'doctor' ? creatorId : '',
      doctorName: creatorRole == 'doctor' ? creatorName : '',
      nurseId: creatorRole == 'nurse' ? creatorId : '',
      nurseName: creatorRole == 'nurse' ? creatorName : '',

      patientId: patientId,
      patientName: patientName,
      note: note,
      createdAt: Timestamp.now(),
      severity: severity,
      followUpDate: followUpDate,
    );
    await _notesService.addNote(newNote);
  }

  Future<void> deleteNote(String noteId) async {
    await _notesService.deleteNote(noteId);
  }
}