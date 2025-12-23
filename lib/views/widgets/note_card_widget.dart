import 'package:flutter/material.dart';
import '../../models/note.dart';
import '../../view_models/notes_vm.dart';
import '../../core/app_colors.dart';
import '../view_notes_screen.dart';

class NoteCardWidget extends StatelessWidget {
  final Note note;
  final NotesViewModel notesVm;
  final bool canDelete;

  const NoteCardWidget({super.key, required this.note, required this.notesVm, required this.canDelete});

  Color _getSeverityColor(String severity) {
    switch (severity) {
      case 'high':
        return AppColors.error;
      case 'medium':
        return AppColors.warning;
      case 'low':
      default:
        return AppColors.secondary;
    }
  }

  void _confirmDelete(BuildContext context) async {
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الملاحظة'),
        content: const Text('هل أنت متأكد من رغبتك في حذف هذه الملاحظة؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      await notesVm.deleteNote(note.noteId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف الملاحظة.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: Icon(Icons.sticky_note_2, size: 30, color: _getSeverityColor(note.severity)),
        title: Text(
          note.note,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('د. ${note.doctorName} - تاريخ: ${note.createdAt.toDate().toString().split(' ')[0]}'),
        trailing: canDelete
            ? IconButton(
          icon: const Icon(Icons.delete, color: AppColors.error),
          onPressed: () => _confirmDelete(context),
        )
            : null,
        onTap: () {

          Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => ViewNotesScreen(note: note),
          ));
        },
      ),
    );
  }
}