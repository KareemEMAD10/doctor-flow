import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../view_models/nurse_log_vm.dart';
import '../../models/app_user.dart';
import '../widgets/loader.dart';

class AddNurseLogScreen extends StatefulWidget {
  final String currentNurseId;

  const AddNurseLogScreen({super.key, required this.currentNurseId});

  @override
  State<AddNurseLogScreen> createState() => _AddNurseLogScreenState();
}

class _AddNurseLogScreenState extends State<AddNurseLogScreen> {
  final _formKey = GlobalKey<FormState>();
  final _logTextController = TextEditingController();

  String? _selectedPatientId;
  DateTime _selectedDate = DateTime.now();
  List<AppUser>? _patientsList;
  bool _isPatientsLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPatients();
  }

  Future<void> _loadPatients() async {
    final vm = Provider.of<NurseLogViewModel>(context, listen: false);
    try {
      final patients = await vm.getAllPatientsForSelection();
      setState(() {
        _patientsList = patients;
        _isPatientsLoading = false;
      });
    } catch (e) {
      debugPrint('Failed to load patients: $e');
      setState(() {
        _isPatientsLoading = false;
      });
    }
  }


  @override
  void dispose() {
    _logTextController.dispose();
    super.dispose();
  }

  Future<void> _selectDateAndTime() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null && mounted) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDate),
      );
      if (pickedTime != null) {
        setState(() {
          _selectedDate = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  void _saveLog() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final vm = Provider.of<NurseLogViewModel>(context, listen: false);
      final patientId = _selectedPatientId!;
      final logText = _logTextController.text.trim();

      try {
        await vm.addNurseLog(
          nurseId: widget.currentNurseId,
          patientId: patientId,
          logText: logText,
          timestamp: _selectedDate,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم تسجيل الملاحظة التمريضية بنجاح.')),
          );
          Navigator.of(context).pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('فشل الحفظ: يرجى التحقق من اتصالك بالإنترنت.')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isPatientsLoading) {
      return const Scaffold(body: Center(child: Loader()));
    }

    if (_patientsList == null || _patientsList!.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('إضافة سجل تمريضي')),
        body: const Center(
          child: Text('لا يوجد مرضى متاحين لإضافة سجل تمريضي لهم.'),
        ),
      );
    }

    return Selector<NurseLogViewModel, bool>(
      selector: (_, vm) => vm.isLoading,
      builder: (context, isLoading, child) {
        final primaryColor = (Theme.of(context).appBarTheme.backgroundColor ?? Colors.blue);
        final secondaryColor = Theme.of(context).colorScheme.secondary;

        return Scaffold(
          appBar: AppBar(
            title: const Text('إضافة سجل تمريضي'),
            backgroundColor: primaryColor,
          ),
          body: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: 'اختيار المريض',
                          border: const OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person_outline, color: primaryColor),
                        ),
                        value: _selectedPatientId,
                        isExpanded: true,
                        hint: const Text('اختر المريض من القائمة'),
                        items: _patientsList!.map((AppUser user) {
                          final displayName = '${user.name} (${user.phoneNumber ?? 'لا يوجد رقم'})';
                          return DropdownMenuItem<String>(
                            value: user.uid,
                            child: Text(displayName, overflow: TextOverflow.ellipsis),
                          );
                        }).toList(),
                        onChanged: isLoading ? null : (String? newValue) {
                          setState(() {
                            _selectedPatientId = newValue;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'الرجاء اختيار المريض';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),


                      ListTile(
                        leading: Icon(Icons.event, color: primaryColor),
                        title: Text(
                          'تاريخ ووقت السجل:',
                          style: TextStyle(color: primaryColor, fontWeight: FontWeight.w500),
                        ),
                        subtitle: Text(
                          DateFormat('yyyy/MM/dd - HH:mm').format(_selectedDate),
                          style: const TextStyle(fontSize: 16),
                        ),
                        trailing: const Icon(Icons.edit),
                        onTap: isLoading ? null : _selectDateAndTime,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(color: Colors.grey.shade300, width: 1),
                        ),
                      ),
                      const SizedBox(height: 15),

                      // حقل نص السجل التمريضي
                      TextFormField(
                        controller: _logTextController,
                        enabled: !isLoading,
                        decoration: const InputDecoration(
                          labelText: 'ملاحظات السجل التمريضي',
                          hintText: 'وصف مفصل لحالة المريض أو الإجراء المتخذ...',
                          border: OutlineInputBorder(),
                          alignLabelWithHint: true,
                        ),
                        maxLines: 6,
                        minLines: 3,
                        validator: (value) {
                          if (value == null || value.isEmpty || value.length < 10) {
                            return 'الرجاء إدخال ملاحظة لا تقل عن 10 أحرف';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 30),

                      // زر الحفظ
                      ElevatedButton.icon(
                        onPressed: isLoading ? null : _saveLog,
                        icon: const Icon(Icons.save, color: Colors.white),
                        label: Text(
                          isLoading ? 'جارٍ الحفظ...' : 'حفظ السجل التمريضي',
                          style: const TextStyle(fontSize: 18, color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: secondaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          elevation: 5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (isLoading)
                Container(
                  color: Colors.black.withOpacity(0.4),
                  child: Center(child: CircularProgressIndicator(color: secondaryColor)),
                ),
            ],
          ),
        );
      },
    );
  }
}