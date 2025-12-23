import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../view_models/treatment_vm.dart';
import '../../view_models/auth_vm.dart';
import '../../models/treatment.dart';
import '../../models/app_user.dart';
import '../../services/locator.dart';
import '../../services/user_service.dart';
import '../../core/app_colors.dart';

class ManageTreatmentScreen extends StatefulWidget {
  final Treatment? treatment;

  const ManageTreatmentScreen({super.key, this.treatment});

  @override
  State<ManageTreatmentScreen> createState() => _ManageTreatmentScreenState();
}

class _ManageTreatmentScreenState extends State<ManageTreatmentScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late DateTime _selectedEndDate;
  String? _selectedPatientId;
  bool _isLoading = false;

  bool get isEditing => widget.treatment != null;

  String? _currentUserRole;
  final UserService _userService = locator<UserService>();


  @override
  void initState() {
    super.initState();
    _currentUserRole = Provider.of<AuthViewModel>(context, listen: false).currentUser?.role;
    _titleController = TextEditingController(text: widget.treatment?.title ?? '');
    _descriptionController = TextEditingController(text: widget.treatment?.description ?? '');

    if (isEditing) {
      _selectedEndDate = widget.treatment!.endDate.toDate();
      _selectedPatientId = widget.treatment!.patientId;
    } else {
      _selectedEndDate = DateTime.now().add(const Duration(days: 7));
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectEndDate(BuildContext context) async {
    if (!mounted) return;

    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedEndDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),

      builder: (context, child) {
        return Theme(
          data: isDarkMode
              ? ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppColors.primary,
              onPrimary: AppColors.textLight,
              surface: Theme.of(context).colorScheme.surface,
              onSurface: AppColors.textLight,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            ),
          )
              : Theme.of(context),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedEndDate) {
      setState(() {
        _selectedEndDate = picked;
      });
    }
  }

  Future<void> _saveTreatment() async {
    if (_currentUserRole == 'patient') return;

    if (_formKey.currentState!.validate() && _selectedPatientId != null && !_isLoading) {

      setState(() {
        _isLoading = true;
      });

      final authVm = Provider.of<AuthViewModel>(context, listen: false);
      final vm = Provider.of<TreatmentViewModel>(context, listen: false);
      final user = authVm.currentUser;

      if (user == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يجب تسجيل الدخول لإكمال العملية.')));
          setState(() { _isLoading = false; });
        }
        return;
      }

      try {
        if (isEditing) {
          // تعديل
          await vm.updateTreatment(
            treatmentId: widget.treatment!.treatmentId,
            title: _titleController.text,
            description: _descriptionController.text,
            endDate: _selectedEndDate,
          );
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تعديل خطة العلاج بنجاح')));
          }
        } else {
          // إضافة
          await vm.addTreatment(
            patientId: _selectedPatientId!,
            creatorId: user.uid,
            creatorRole: user.role,
            title: _titleController.text,
            description: _descriptionController.text,
            endDate: _selectedEndDate,
          );
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إضافة خطة العلاج بنجاح')));
          }
        }

        if (mounted) {
          Navigator.pop(context);
        }

      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('فشل العملية: $e')));
        }
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    } else if (!_isLoading && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الرجاء إكمال جميع الحقول واختيار مريض.')));
    }
  }


  Future<void> _deleteTreatment() async {
    if (!isEditing || _currentUserRole == 'patient') return;

    final vm = Provider.of<TreatmentViewModel>(context, listen: false);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من رغبتك في حذف خطة العلاج هذه؟'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('إلغاء')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('حذف', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (!mounted) return;

    if (confirm == true) {
      try {
        await vm.deleteTreatment(widget.treatment!.treatmentId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حذف خطة العلاج بنجاح')));
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('فشل الحذف: $e')));
        }
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    final isStaff = _currentUserRole == 'doctor' || _currentUserRole == 'nurse' || _currentUserRole == 'admin';
    final isPatientView = _currentUserRole == 'patient' && isEditing;
    final inputDecorationTheme = Theme.of(context).inputDecorationTheme;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = Theme.of(context).textTheme.bodyMedium?.color ?? AppColors.textDark;


    InputDecoration baseDecoration = const InputDecoration(
      border: OutlineInputBorder(),
    );
    baseDecoration = baseDecoration.applyDefaults(inputDecorationTheme);


    if (isPatientView) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('تفاصيل العلاج'),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: _PatientTreatmentDetails(
            treatment: widget.treatment!,
            userService: _userService,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'تعديل خطة علاج' : 'إضافة خطة علاج جديدة'),
        actions: [
          if (isEditing && isStaff)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: _deleteTreatment,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Consumer<TreatmentViewModel>(
            builder: (context, vm, child) {
              return StreamBuilder<List<AppUser>>(
                stream: vm.getPatientsStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('خطأ في جلب بيانات المرضى: ${snapshot.error}'));
                  }

                  final patients = snapshot.data ?? [];
                  final isPatientDropdownEnabled = !isEditing;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      DropdownButtonFormField<String>(
                        decoration: baseDecoration.copyWith(
                          labelText: 'اختر المريض',
                          filled: !isPatientDropdownEnabled,
                          fillColor: isPatientDropdownEnabled
                              ? inputDecorationTheme.fillColor
                              : Theme.of(context).colorScheme.surface,
                        ),
                        value: _selectedPatientId,
                        hint: const Text('اسم المريض ورقم الهاتف'),
                        style: TextStyle(color: primaryTextColor, fontSize: 16),
                        items: patients.map((AppUser user) {
                          return DropdownMenuItem<String>(
                            value: user.uid,
                            child: Text(
                              '${user.name} - ${user.phoneNumber ?? ''}',
                              style: TextStyle(color: primaryTextColor),
                            ),
                          );
                        }).toList(),
                        onChanged: isPatientDropdownEnabled ? (String? newValue) {
                          setState(() {
                            _selectedPatientId = newValue;
                          });
                        } : null,
                        validator: (value) => value == null ? 'الرجاء اختيار مريض' : null,
                        isDense: true,
                        isExpanded: true,
                        menuMaxHeight: 300,
                      ),

                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _titleController,
                        decoration: baseDecoration.copyWith(
                          labelText: 'عنوان الخطة (مثال: علاج طبيعي)',
                        ),
                        validator: (value) => value!.isEmpty ? 'الرجاء إدخال عنوان' : null,
                      ),

                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _descriptionController,
                        decoration: baseDecoration.copyWith(
                          labelText: 'الوصف التفصيلي للعلاج',
                        ),
                        maxLines: 4,
                        validator: (value) => value!.isEmpty ? 'الرجاء إدخال وصف' : null,
                      ),

                      const SizedBox(height: 16),

                      ListTile(
                        title: const Text('تاريخ الانتهاء'),
                        subtitle: Text(DateFormat('yyyy-MM-dd').format(_selectedEndDate)),
                        trailing: Icon(Icons.calendar_today, color: primaryTextColor),
                        onTap: isStaff ? () => _selectEndDate(context) : null,
                        tileColor: isDarkMode ? Theme.of(context).colorScheme.surface : Colors.grey[100],
                        shape: RoundedRectangleBorder(

                          borderRadius: (baseDecoration.border is OutlineInputBorder)
                              ? (baseDecoration.border as OutlineInputBorder).borderRadius
                              : BorderRadius.circular(10),
                          side: BorderSide(
                              color: isDarkMode ? inputDecorationTheme.enabledBorder?.borderSide.color ?? AppColors.grey : Colors.grey,
                              width: 1
                          ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      ElevatedButton(
                        onPressed: _saveTreatment,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                        ),
                        child: _isLoading
                            ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            )
                        )
                            : Text(isEditing ? 'تعديل وحفظ الخطة' : 'إضافة الخطة'),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PatientTreatmentDetails extends StatelessWidget {
  final Treatment treatment;
  final UserService userService;

  const _PatientTreatmentDetails({required this.treatment, required this.userService});

  Widget _buildDetailRow(String label, String value, IconData icon, Color color, BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      color: isDarkMode ? Theme.of(context).colorScheme.surface : null,
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(value, style: const TextStyle(fontSize: 16)),
      ),
    );
  }

  Color _getStatusColor(String status) {
    return status == 'completed' ? AppColors.secondary : AppColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    final formattedStart = DateFormat('yyyy-MM-dd').format(treatment.startDate.toDate());
    final formattedEnd = DateFormat('yyyy-MM-dd').format(treatment.endDate.toDate());

    final String creatorUid = treatment.doctorId.isNotEmpty
        ? treatment.doctorId
        : treatment.nurseId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDetailRow(
          'عنوان العلاج',
          treatment.title,
          Icons.star,
          Theme.of(context).primaryColor,
          context,
        ),
        _buildDetailRow(
          'التفاصيل',
          treatment.description,
          Icons.description,
          Colors.grey.shade700,
          context,
        ),
        _buildDetailRow(
          'تاريخ البدء',
          formattedStart,
          Icons.access_time,
          Colors.orange.shade700,
          context,
        ),
        _buildDetailRow(
          'تاريخ الانتهاء المتوقع',
          formattedEnd,
          Icons.date_range,
          Colors.red.shade700,
          context,
        ),
        _buildDetailRow(
          'الحالة',
          treatment.status == 'completed' ? 'مكتمل' : 'نشط',
          treatment.status == 'completed' ? Icons.check_circle : Icons.watch_later,
          _getStatusColor(treatment.status),
          context,
        ),

        const SizedBox(height: 16),

        if (creatorUid.isNotEmpty)
          FutureBuilder<AppUser?>(
            future: userService.getUser(creatorUid),
            builder: (ctx, creatorSnapshot) {
              if (creatorSnapshot.connectionState == ConnectionState.waiting) {
                return Center(child: Text('جاري جلب بيانات المنشئ...', style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color)));
              }
              if (creatorSnapshot.data != null) {
                final creator = creatorSnapshot.data!;
                return _buildDetailRow(
                  'بواسطة',
                  '${creator.role == 'doctor' ? 'د. ' : ''}${creator.name} (${creator.role})',
                  Icons.person_pin,
                  Colors.purple.shade700,
                  context,
                );
              }
              return const SizedBox.shrink();
            },
          ),
      ],
    );
  }
}