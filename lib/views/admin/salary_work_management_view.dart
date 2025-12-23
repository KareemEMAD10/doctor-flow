import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../models/app_user.dart';
import '../../../view_models/admin_vm.dart';
import '../../../core/app_colors.dart';
import 'package:intl/intl.dart';

class EditSalaryDialog extends StatefulWidget {
  final AppUser user;
  const EditSalaryDialog({super.key, required this.user});

  @override
  State<EditSalaryDialog> createState() => _EditSalaryDialogState();
}

class _EditSalaryDialogState extends State<EditSalaryDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _salaryController = TextEditingController();
  final TextEditingController _hoursController = TextEditingController();

  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  String _transactionType = 'bonus';

  @override
  void initState() {
    super.initState();
    _salaryController.text = widget.user.salary?.toString() ?? '';
    _hoursController.text = widget.user.workingHoursWeekly?.toString() ?? '';
  }

  @override
  void dispose() {
    _salaryController.dispose();
    _hoursController.dispose();
    _amountController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _submitSalaryHours(AdminViewModel adminVm) async {
    if (_formKey.currentState!.validate()) {
      double? newSalary = double.tryParse(_salaryController.text.trim());
      int? newHours = int.tryParse(_hoursController.text.trim());

      Map<String, dynamic> updates = {};

      if (newSalary != (widget.user.salary ?? -1)) {
        updates['salary'] = newSalary;
      }
      if (newHours != (widget.user.workingHoursWeekly ?? -1)) {
        updates['working_hours_weekly'] = newHours;
      }

      if (updates.isEmpty) {
        if (mounted) Navigator.of(context).pop();
        return;
      }

      try {
        await adminVm.updateUserDetails(widget.user.uid, updates);
        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('✅ تم تحديث المرتب وساعات العمل بنجاح.')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('❌ فشل التحديث: ${adminVm.errorMessage ?? 'خطأ غير معروف'}')),
          );
        }
      }
    }
  }

  void _submitTransaction() async {
    if (_amountController.text.isEmpty || _reasonController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إدخال المبلغ والسبب للمعاملة.')),
      );
      return;
    }

    double? amount = double.tryParse(_amountController.text.trim());

    if (amount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إدخال مبلغ صحيح.')),
      );
      return;
    }

    Map<String, dynamic> transactionRecord = {
      'user_id': widget.user.uid,
      'user_name': widget.user.name,
      'type': _transactionType,
      'amount': amount,
      'reason': _reasonController.text.trim(),
      'timestamp': FieldValue.serverTimestamp(),
      'admin_uid': FirebaseAuth.instance.currentUser?.uid ?? 'unknown_admin',
    };

    try {
      await FirebaseFirestore.instance.collection('transactions').add(transactionRecord);

      if (mounted) {
        _amountController.clear();
        _reasonController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('✅ تم تسجيل المعاملة (${_transactionType == 'bonus' ? 'زيادة' : 'خصم'}) بنجاح.')),
        );
      }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ فشل تسجيل المعاملة: ${e.toString()}')),
        );
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    final adminVm = Provider.of<AdminViewModel>(context, listen: false);

    return AlertDialog(
      title: Text('تعديل بيانات ${widget.user.name}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('تعديل الراتب وساعات العمل الأساسية:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const Divider(),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildTextField(_salaryController, 'الراتب الأساسي', Icons.attach_money, isNumeric: true),
                  _buildTextField(_hoursController, 'ساعات العمل الأسبوعية', Icons.schedule, isNumeric: true),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: adminVm.isLoading ? null : () => _submitSalaryHours(adminVm),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                    child: adminVm.isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('حفظ الراتب والساعات'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Text('إضافة خصم أو زيادة مؤقتة:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildTransactionTypeChip('زيادة', 'bonus', Colors.green),
                const SizedBox(width: 10),
                _buildTransactionTypeChip('خصم', 'deduction', Colors.red),
              ],
            ),
            const SizedBox(height: 10),
            _buildTextField(_amountController, 'المبلغ', Icons.money_off, isNumeric: true, isOptional: false),
            _buildTextField(_reasonController, 'السبب', Icons.description, isOptional: false),

            ElevatedButton(
              onPressed: adminVm.isLoading ? null : _submitTransaction,
              style: ElevatedButton.styleFrom(
                  backgroundColor: _transactionType == 'bonus' ? Colors.green : Colors.red,
                  foregroundColor: Colors.white
              ),
              child: adminVm.isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text('تسجيل ${_transactionType == 'bonus' ? 'زيادة' : 'خصم'}'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إغلاق'),
        ),
      ],
    );
  }

  Widget _buildTransactionTypeChip(String label, String type, Color color) {
    bool isSelected = _transactionType == type;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: color.withOpacity(0.7),
      labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _transactionType = type;
          });
        }
      },
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool isNumeric = false, bool isOptional = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
          controller: controller,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(icon),
            border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
          ),
          keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
          validator: (value) {
            if (isOptional && (value == null || value.isEmpty)) return null;
            if (value == null || value.isEmpty) return 'الرجاء إدخال $label';
            if (isNumeric && double.tryParse(value) == null) return 'قيمة رقمية غير صحيحة';
            return null;
          }
      ),
    );
  }
}

class SalaryWorkManagementView extends StatefulWidget {
  const SalaryWorkManagementView({super.key});

  @override
  State<SalaryWorkManagementView> createState() => _SalaryWorkManagementViewState();
}

class _SalaryWorkManagementViewState extends State<SalaryWorkManagementView> {
  String _selectedRole = 'doctor';

  final List<String> _roles = ['doctor', 'nurse'];
  final Map<String, String> _roleNames = {
    'doctor': 'الأطباء',
    'nurse': 'الممرضون',
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('عرض قائمة:'),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: _selectedRole,
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _selectedRole = newValue;
                    });
                  }
                },
                items: _roles.map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(_roleNames[value]!, style: const TextStyle(fontSize: 16)),
                  );
                }).toList(),
              ),
            ],
          ),
        ),

        const Divider(height: 1),

        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .where('role', isEqualTo: _selectedRole)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(child: Text('لا يوجد ${_roleNames[_selectedRole]} في النظام.'));
              }

              final users = snapshot.data!.docs.map(
                    (doc) => AppUser.fromFirestore(doc as DocumentSnapshot<Map<String, dynamic>>),
              ).toList();

              return ListView.builder(
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index];
                  return _buildUserListItem(user);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildUserListItem(AppUser user) {
    String salaryText = user.salary != null ? '${NumberFormat.currency(symbol: '', decimalDigits: 0).format(user.salary!)}' : 'غير محدد';
    String hoursText = user.workingHoursWeekly != null ? '${user.workingHoursWeekly} ساعة/أسبوع' : 'غير محدد';

    return ListTile(
      leading: const Icon(Icons.badge, color: AppColors.primary),
      title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text('الراتب الأساسي: $salaryText | ساعات العمل: $hoursText'),
      trailing: IconButton(
        icon: const Icon(Icons.edit, color: AppColors.primary),
        onPressed: () {
          _showEditSalaryDialog(user);
        },
      ),
    );
  }

  void _showEditSalaryDialog(AppUser user) {
    showDialog(
      context: context,
      builder: (context) => EditSalaryDialog(user: user),
    );
  }
}