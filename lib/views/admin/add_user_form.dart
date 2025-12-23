import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/app_colors.dart';
import '../../../models/app_user.dart';
import '../../../view_models/admin_vm.dart';

class AddUserForm extends StatefulWidget {
  const AddUserForm({super.key});

  @override
  State<AddUserForm> createState() => _AddUserFormState();
}

class _AddUserFormState extends State<AddUserForm> {
  final _formKey = GlobalKey<FormState>();

  String _selectedRole = 'patient';
  final List<String> _roles = ['doctor', 'nurse', 'patient'];

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _specializationController = TextEditingController();
  final TextEditingController _salaryController = TextEditingController();
  final TextEditingController _workingHoursController = TextEditingController();


  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _specializationController.dispose();
    _salaryController.dispose();
    _workingHoursController.dispose();
    super.dispose();
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {

      AdminViewModel adminVm = Provider.of<AdminViewModel>(context, listen: false);

      final newUser = AppUser(
        uid: '',
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        role: _selectedRole,
        phoneNumber: _phoneController.text.trim().isNotEmpty ? _phoneController.text.trim() : null,
        specialization: (_selectedRole == 'doctor' || _selectedRole == 'nurse')
            ? _specializationController.text.trim()
            : null,
        salary: (_salaryController.text.trim().isNotEmpty)
            ? double.tryParse(_salaryController.text.trim())
            : null,
        workingHoursWeekly: (_workingHoursController.text.trim().isNotEmpty)
            ? int.tryParse(_workingHoursController.text.trim())
            : null,
      );

      try {
        await adminVm.addUser(newUser, _passwordController.text.trim());
        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('✅ تم إضافة المستخدم بنجاح.')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('❌ فشل الإضافة: ${adminVm.errorMessage ?? 'خطأ غير معروف'}')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('دور المستخدم:', style: TextStyle(fontWeight: FontWeight.bold)),
            DropdownButtonFormField<String>(
              value: _selectedRole,
              items: _roles.map((role) => DropdownMenuItem(
                value: role,
                child: Text(role == 'doctor' ? 'طبيب' : (role == 'nurse' ? 'ممرض' : 'مريض')),
              )).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedRole = value!;
                });
              },
            ),
            const SizedBox(height: 16),

            _buildTextField(_nameController, 'الاسم الكامل', Icons.person),
            _buildTextField(_emailController, 'البريد الإلكتروني', Icons.email, isEmail: true),
            _buildTextField(_passwordController, 'كلمة المرور', Icons.lock, isPassword: true),
            _buildTextField(_phoneController, 'رقم الهاتف (اختياري)', Icons.phone, isNumeric: true),

            if (_selectedRole == 'doctor' || _selectedRole == 'nurse') ...[
              const Divider(),
              _buildTextField(_specializationController, _selectedRole == 'doctor' ? 'التخصص' : 'القسم', Icons.work),
              _buildTextField(_salaryController, 'الراتب الأساسي', Icons.attach_money, isNumeric: true, isOptional: true),
              _buildTextField(_workingHoursController, 'ساعات العمل الأسبوعية', Icons.schedule, isNumeric: true, isOptional: true),
            ],

            const SizedBox(height: 24),

            Center(
              child: ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                ),
                child: const Text('إضافة المستخدم'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool isEmail = false, bool isPassword = false, bool isNumeric = false, bool isOptional = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
        keyboardType: isNumeric ? TextInputType.number : (isEmail ? TextInputType.emailAddress : TextInputType.text),
        obscureText: isPassword,
        validator: (value) {
          if (isOptional && (value == null || value.isEmpty)) return null;
          if (value == null || value.isEmpty) {
            return 'الرجاء إدخال $label';
          }
          if (isEmail && !value.contains('@')) {
            return 'الرجاء إدخال بريد إلكتروني صحيح';
          }
          if (isNumeric && double.tryParse(value) == null) {
            return 'الرجاء إدخال قيمة رقمية';
          }
          return null;
        },
      ),
    );
  }
}