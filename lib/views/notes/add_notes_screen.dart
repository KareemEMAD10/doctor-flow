import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../views/widgets/custom_button.dart';
import '../../views/widgets/custom_textfield.dart';
import '../../view_models/notes_vm.dart';
import '../../view_models/auth_vm.dart';

class AddNotesScreen extends StatefulWidget {
  final String patientId;
  final String patientName;

  const AddNotesScreen({super.key, required this.patientId, required this.patientName});

  @override
  State<AddNotesScreen> createState() => _AddNotesScreenState();
}

class _AddNotesScreenState extends State<AddNotesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();
  String _selectedSeverity = 'low';
  DateTime? _followUpDate;

  Future<void> _addNote() async {
    if (_formKey.currentState!.validate()) {
      final authVm = Provider.of<AuthViewModel>(context, listen: false);
      final notesVm = Provider.of<NotesViewModel>(context, listen: false);
      final creator = authVm.currentUser!;

      try {
        await notesVm.addNote(
          patientId: widget.patientId,
          patientName: widget.patientName,
          note: _noteController.text.trim(),
          severity: _selectedSeverity,
          creatorId: creator.uid,
          creatorName: creator.name,
          creatorRole: creator.role,
          followUpDate: _followUpDate?.toIso8601String().split('T').first,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم إضافة الملاحظة بنجاح.')),
          );
          Navigator.of(context).pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('فشل إضافة الملاحظة: $e')),
          );
        }
      }
    }
  }

  Future<void> _pickFollowUpDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _followUpDate ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _followUpDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('إضافة ملاحظة لـ ${widget.patientName}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                controller: _noteController,
                labelText: 'الملاحظة الطبية',
                icon: Icons.notes,
                keyboardType: TextInputType.multiline,
                validator: (val) => val!.isEmpty ? 'الرجاء إدخال الملاحظة' : null,
              ),
              const SizedBox(height: 15),


              DropdownButtonFormField<String>(
                value: _selectedSeverity,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.warning_amber),
                  labelText: 'مستوى الخطورة',
                ),
                items: ['low', 'medium', 'high'].map((severity) {
                  return DropdownMenuItem(
                    value: severity,
                    child: Text(severity.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedSeverity = value!;
                  });
                },
              ),
              const SizedBox(height: 15),


              ListTile(
                leading: const Icon(Icons.calendar_today, color: AppColors.primary),
                title: Text(
                  _followUpDate == null
                      ? 'اختر تاريخ المتابعة (اختياري)'
                      : 'تاريخ المتابعة: ${_followUpDate!.toIso8601String().split('T').first}',
                ),
                trailing: const Icon(Icons.edit),
                onTap: _pickFollowUpDate,
              ),
              const Divider(),
              const SizedBox(height: 30),

              CustomButton(
                text: 'حفظ الملاحظة',
                onPressed: _addNote,
              ),
            ],
          ),
        ),
      ),
    );
  }
}