import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/app_user.dart';
import '../../../core/app_colors.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReportSubmissionDialog extends StatefulWidget {
  final AppUser user;
  const ReportSubmissionDialog({super.key, required this.user});

  @override
  State<ReportSubmissionDialog> createState() => _ReportSubmissionDialogState();
}

class _ReportSubmissionDialogState extends State<ReportSubmissionDialog> {
  final TextEditingController _reportController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _reportController.dispose();
    super.dispose();
  }

  void _submitReport() async {
    if (!_formKey.currentState!.validate()) return;

    final reportText = _reportController.text.trim();

    Map<String, dynamic> reportRecord = {
      'user_id': widget.user.uid,
      'user_name': widget.user.name,
      'user_role': widget.user.role,
      'report_text': reportText,
      'report_type': widget.user.role == 'patient' ? 'Patient Status' : 'Performance Review',
      'timestamp': FieldValue.serverTimestamp(),
      'admin_uid': FirebaseAuth.instance.currentUser?.uid ?? 'unknown_admin',
    };

    try {
      await FirebaseFirestore.instance.collection('user_reports').add(reportRecord);

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ تم تسجيل التقرير بنجاح.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ فشل تسجيل التقرير: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    String reportTitle;
    if (widget.user.role == 'patient') {
      reportTitle = 'تسجيل تقرير حالة المريض';
    } else {
      reportTitle = 'تسجيل تقييم مستوى الأداء';
    }

    return AlertDialog(
      title: Text(reportTitle),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _reportController,
          maxLines: 5,
          decoration: InputDecoration(
            labelText: 'التقرير التفصيلي / الملاحظات',
            border: const OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'الرجاء كتابة التقرير.';
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: _submitReport,
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
          child: const Text('حفظ التقرير'),
        ),
      ],
    );
  }
}

// ReportsManagementView: الشاشة الرئيسية للتبويب
class ReportsManagementView extends StatefulWidget {
  const ReportsManagementView({super.key});

  @override
  State<ReportsManagementView> createState() => _ReportsManagementViewState();
}

class _ReportsManagementViewState extends State<ReportsManagementView> {
  String _selectedRole = 'doctor';
  final List<String> _roles = ['doctor', 'nurse', 'patient'];

  final Map<String, String> _roleNames = {
    'doctor': 'الأطباء',
    'nurse': 'الممرضون',
    'patient': 'المرضى',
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
    String actionLabel = user.role == 'patient' ? 'إضافة/عرض حالة' : 'إضافة/عرض تقييم';

    return ListTile(
      leading: const Icon(Icons.description, color: AppColors.secondary),
      title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(user.email),
      trailing: ElevatedButton.icon(
        icon: const Icon(Icons.note_add),
        label: Text(actionLabel),
        onPressed: () {
          _showReportDialog(user);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.secondary,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }

  void _showReportDialog(AppUser user) {
    showDialog(
      context: context,
      builder: (context) => ReportSubmissionDialog(user: user),
    );
  }
}