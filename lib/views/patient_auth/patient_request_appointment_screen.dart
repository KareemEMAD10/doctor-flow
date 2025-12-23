import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/appointment.dart';
import '../../models/app_user.dart';
import '../../view_models/appointment_vm.dart';
import '../../view_models/auth_vm.dart';
import '../../core/app_colors.dart';

extension TimestampExtension on DateTime {
  Timestamp toTimestamp() => Timestamp.fromDate(this);
}

class PatientRequestAppointmentScreen extends StatefulWidget {
  const PatientRequestAppointmentScreen({super.key});

  @override
  State<PatientRequestAppointmentScreen> createState() => _PatientRequestAppointmentScreenState();
}

class _PatientRequestAppointmentScreenState extends State<PatientRequestAppointmentScreen> {
  final _reasonController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  String? _selectedDoctorId;
  String? _selectedDoctorName;

  String? _selectedNurseId;
  String? _selectedNurseName;

  bool _isDoctorSelected = true;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = Provider.of<AppointmentViewModel>(context, listen: false);
      vm.fetchDoctors();
      vm.fetchNurses();
    });
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _requestAppointment() async {
    if (!_formKey.currentState!.validate() || _selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء تعبئة جميع الحقول واختيار تاريخ ووقت.')),
      );
      return;
    }

    if (_isDoctorSelected) {
      if (_selectedDoctorId == null || _selectedDoctorName == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('الرجاء اختيار الطبيب.')),
        );
        return;
      }
    } else {
      if (_selectedNurseId == null || _selectedNurseName == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('الرجاء اختيار الممرض.')),
        );
        return;
      }
    }

    final authVm = Provider.of<AuthViewModel>(context, listen: false);
    final appointmentVm = Provider.of<AppointmentViewModel>(context, listen: false);
    final AppUser user = authVm.currentUser!;
    final newAppointment = Appointment(
      appointmentId: '',
      patientId: user.uid,
      patientName: user.name,
      reason: _reasonController.text,
      date: _selectedDate!.toIso8601String().split('T')[0],
      time: _selectedTime!.format(context),
      status: 'Pending',
      createdAt: _selectedDate!.toTimestamp(),
      doctorId: _isDoctorSelected ? _selectedDoctorId! : null,
      doctorName: _isDoctorSelected ? _selectedDoctorName! : null,
      nurseId: !_isDoctorSelected ? _selectedNurseId! : null,
      nurseName: !_isDoctorSelected ? _selectedNurseName! : null,
    );


    await appointmentVm.requestAppointment(newAppointment);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إرسال طلب الموعد بنجاح!')),
      );
      Navigator.of(context).pop();
    }
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2027),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _selectedTime = null;
      });
    }
  }

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(title: const Text('طلب موعد جديد')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              // 1. تبديل لاختيار طبيب/ممرض
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('طبيب'),
                      selected: _isDoctorSelected,
                      selectedColor: primaryColor.withOpacity(0.2),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _isDoctorSelected = true;
                            _selectedNurseId = null;
                            _selectedNurseName = null;
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('ممرض'),
                      selected: !_isDoctorSelected,
                      selectedColor: primaryColor.withOpacity(0.2),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _isDoctorSelected = false;
                            _selectedDoctorId = null;
                            _selectedDoctorName = null;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              if (_isDoctorSelected)
                _buildDoctorDropdown(primaryColor),

              if (!_isDoctorSelected)
                _buildNurseDropdown(primaryColor),
              const SizedBox(height: 20),

              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'التاريخ',
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _selectedDate == null ? 'اختر التاريخ' : _selectedDate!.toIso8601String().split('T')[0],
                    style: TextStyle(color: _selectedDate == null ? AppColors.textDark.withOpacity(0.6) : AppColors.textDark),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              InkWell(
                onTap: _pickTime,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'الوقت',
                    prefixIcon: Icon(Icons.access_time),
                  ),
                  child: Text(
                    _selectedTime == null ? 'اختر الوقت' : _selectedTime!.format(context),
                    style: TextStyle(color: _selectedTime == null ? AppColors.textDark.withOpacity(0.6) : AppColors.textDark),
                  ),
                ),
              ),
              const SizedBox(height: 20),


              TextFormField(
                controller: _reasonController,
                decoration: const InputDecoration(
                  labelText: 'سبب الموعد',
                  hintText: 'وصف مختصر لسبب طلب الموعد...',
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الرجاء إدخال سبب الموعد';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 40),

              Consumer<AppointmentViewModel>(
                builder: (context, vm, child) {
                  return ElevatedButton(
                    onPressed: vm.isLoading ? null : _requestAppointment,
                    child: vm.isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('إرسال طلب الموعد'),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDoctorDropdown(Color primaryColor) {
    return Consumer<AppointmentViewModel>(
      builder: (context, vm, child) {
        if (vm.doctorsStream == null) {
          return const Center(child: Text('تحميل الأطباء...'));
        }

        return StreamBuilder<List<AppUser>>(
          stream: vm.doctorsStream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('خطأ في جلب الأطباء: ${snapshot.error}'));
            }

            final doctors = snapshot.data ?? [];
            if (doctors.isEmpty) {
              return const Center(child: Text('لا يوجد أطباء متاحون حالياً.'));
            }

            return DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: 'اختر الطبيب',
                prefixIcon: Icon(Icons.local_hospital, color: primaryColor),
              ),
              value: _selectedDoctorId,
              items: doctors.map((doc) {
                return DropdownMenuItem<String>(
                  value: doc.uid,
                  child: Text(doc.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedDoctorId = value;
                  final selectedDoctor = doctors.firstWhere((d) => d.uid == value);
                  _selectedDoctorName = selectedDoctor.name;
                });
              },
              validator: (value) => value == null ? 'الرجاء اختيار طبيب' : null,
            );
          },
        );
      },
    );
  }

  Widget _buildNurseDropdown(Color primaryColor) {
    return Consumer<AppointmentViewModel>(
      builder: (context, vm, child) {
        if (vm.nursesStream == null) {
          return const Center(child: Text('تحميل الممرضين...'));
        }

        return StreamBuilder<List<AppUser>>(
          stream: vm.nursesStream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('خطأ في جلب الممرضين: ${snapshot.error}'));
            }

            final nurses = snapshot.data ?? [];
            if (nurses.isEmpty) {
              return const Center(child: Text('لا يوجد ممرضون متاحون حالياً.'));
            }

            return DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: 'اختر الممرض',
                prefixIcon: Icon(Icons.people, color: primaryColor),
              ),
              value: _selectedNurseId,
              items: nurses.map((doc) {
                return DropdownMenuItem<String>(
                  value: doc.uid,
                  child: Text(doc.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedNurseId = value;
                  final selectedNurse = nurses.firstWhere((d) => d.uid == value);
                  _selectedNurseName = selectedNurse.name;
                });
              },
              validator: (value) => value == null ? 'الرجاء اختيار ممرض' : null,
            );
          },
        );
      },
    );
  }
}