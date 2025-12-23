import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/note.dart';
import '../../view_models/notes_vm.dart';
import '../../view_models/auth_vm.dart';
import '../widgets/note_card_widget.dart';

class NurseNotesScreen extends StatefulWidget {
  const NurseNotesScreen({super.key});

  @override
  State<NurseNotesScreen> createState() => _NurseNotesScreenState();
}

class _NurseNotesScreenState extends State<NurseNotesScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authVm = Provider.of<AuthViewModel>(context, listen: false);
      final notesVm = Provider.of<NotesViewModel>(context, listen: false);

      if (authVm.currentUser != null) {

        notesVm.fetchUserNotes(authVm.currentUser!.uid, authVm.currentUser!.role);
      }
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('ملاحظات التمريض'),
      ),

      body: Consumer<NotesViewModel>(
        builder: (context, notesVm, child) {
          if (notesVm.notesStream == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return StreamBuilder<List<Note>>(
            stream: notesVm.notesStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('خطأ: ${snapshot.error}'));
              }
              final notes = snapshot.data ?? [];
              if (notes.isEmpty) {
                return const Center(child: Text('لم يتم تسجيل أي ملاحظات من قبل فريق التمريض بعد.'));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(10),
                itemCount: notes.length,
                itemBuilder: (context, index) {
                  final note = notes[index];
                  return NoteCardWidget(note: note, notesVm: notesVm, canDelete: true);
                },
              );
            },
          );
        },
      ),
    );
  }
}