import 'package:doctor_flow/views/notes/nurse_notes_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../view_models/auth_vm.dart';
import '../../models/app_user.dart';
import '../../core/app_colors.dart';
import '../appointments/appointments_screen.dart';
import '../chat/chats_list_wrapper.dart';
import '../notes/doctor_notes_screen.dart';
import '../notes/patient_notes_screen.dart';
import '../treatments/treatments_screen.dart';
import '../nurses_logs/nurses_logs_screen.dart';
import '../patients_list_screen.dart';
import '../profile_screen.dart';
import '../patient_auth/patient_appointments_screen.dart';
import '../admin/admin_management_screen.dart';
import '../employee_data/employee_data_view.dart';


const int _VISIBLE_ITEMS_COUNT = 3;

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  final GlobalKey _bottomNavKey = GlobalKey();

  List<Map<String, dynamic>> _getDashboardItems(AppUser user) {
    String role = user.role;
    String currentUserId = user.uid;

    if (role == 'doctor') {
      return [
        {'title': 'مرضاي', 'icon': Icons.group, 'widget': const PatientsListScreen()},
        {'title': 'المواعيد', 'icon': Icons.calendar_today, 'widget': const AppointmentsScreen()},
        {'title': 'العلاج', 'icon': Icons.healing, 'widget': const TreatmentsScreen()},
        {'title': 'الملاحظات', 'icon': Icons.note_alt, 'widget': const DoctorNotesScreen()},
        {'title': 'بيانات العمل', 'icon': Icons.account_balance_wallet, 'widget': EmployeeDataView(user: user)},
        {'title': 'الدردشة', 'icon': Icons.chat_bubble_outline, 'widget': const ChatsListWrapper()},
        {'title': 'الملف الشخصي', 'icon': Icons.person, 'widget': const ProfileScreen()},
      ];
    } else if (role == 'nurse') {
      return [
        {'title': 'المرضى', 'icon': Icons.group, 'widget': const PatientsListScreen()},
        {'title': 'المواعيد', 'icon': Icons.calendar_today, 'widget': const AppointmentsScreen()},
        {'title': 'العلاج', 'icon': Icons.healing, 'widget': const TreatmentsScreen()},
        {'title': 'الملاحظات', 'icon': Icons.note_alt, 'widget': const NurseNotesScreen()},
        {'title': 'سجلاتي', 'icon': Icons.local_hospital, 'widget': NursesLogsScreen(currentNurseId: currentUserId)},
        {'title': 'بيانات العمل', 'icon': Icons.account_balance_wallet, 'widget': EmployeeDataView(user: user)},
        {'title': 'الدردشة', 'icon': Icons.chat_bubble_outline, 'widget': const ChatsListWrapper()},
        {'title': 'الملف الشخصي', 'icon': Icons.person, 'widget': const ProfileScreen()},
      ];
    } else if (role == 'patient') {
      return [
        {'title': 'المواعيد', 'icon': Icons.calendar_today, 'widget': const PatientAppointmentsScreen()},
        {'title': 'العلاج', 'icon': Icons.healing, 'widget': const TreatmentsScreen()},
        {'title': 'الملاحظات', 'icon': Icons.note_alt, 'widget': const PatientNotesScreen()},
        {'title': 'الدردشة', 'icon': Icons.chat_bubble_outline, 'widget': const ChatsListWrapper()},
        {'title': 'الملف الشخصي', 'icon': Icons.person, 'widget': const ProfileScreen()},
      ];
    } else if (role == 'admin') {
      return [
        {'title': 'الإدارة', 'icon': Icons.admin_panel_settings, 'widget': const AdminManagementScreen()},
        {'title': 'الدردشة', 'icon': Icons.chat_bubble_outline, 'widget': const ChatsListWrapper()},
        {'title': 'الملف الشخصي', 'icon': Icons.person, 'widget': const ProfileScreen()},
      ];
    } else { // Default/Fallback
      return [
        {'title': 'الملف الشخصي', 'icon': Icons.person, 'widget': const ProfileScreen()},
      ];
    }
  }

  void _onItemTapped(int index, List<Map<String, dynamic>> allItems, BuildContext context) {
    if (index < _VISIBLE_ITEMS_COUNT) {
      setState(() {
        _selectedIndex = index;
      });
    } else if (index == _VISIBLE_ITEMS_COUNT) {
    }
  }

  void _showPopupMenu(BuildContext context, List<Map<String, dynamic>> hiddenItems) async {
    final RenderBox? button = _bottomNavKey.currentContext?.findRenderObject() as RenderBox?;
    if (button == null) return;
    final Offset buttonPosition = button.localToGlobal(Offset.zero);
    final double buttonWidth = button.size.width / (_VISIBLE_ITEMS_COUNT + 1);
    final double buttonHeight = button.size.height;
    final RelativeRect position = RelativeRect.fromLTRB(

      buttonPosition.dx + (buttonWidth * _VISIBLE_ITEMS_COUNT),
      buttonPosition.dy - (56.0 * hiddenItems.length) + buttonHeight,
      0,
      buttonPosition.dy + buttonHeight,
    );

    final selectedValue = await showMenu<int>(
      context: context,
      position: position,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15.0),
      ),
      elevation: 8,
      items: hiddenItems.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        final originalIndex = _VISIBLE_ITEMS_COUNT + index;
        return PopupMenuItem<int>(
          value: originalIndex,
          child: Row(
            children: [
              Icon(item['icon'] as IconData, color: AppColors.primary),
              const SizedBox(width: 10),
              Text(item['title'] as String),
            ],
          ),
        );
      }).toList(),
    );

    if (selectedValue != null && mounted) {
      setState(() {
        _selectedIndex = selectedValue;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authVm = Provider.of<AuthViewModel>(context);
    final user = authVm.currentUser;

    if (user == null) {
      return const Center(child: Text('خطأ في بيانات المستخدم.'));
    }

    final allItems = _getDashboardItems(user);

    final bool hasMoreItems = allItems.length > _VISIBLE_ITEMS_COUNT;

    final List<Map<String, dynamic>> visibleItems = allItems.take(_VISIBLE_ITEMS_COUNT).toList();

    if (hasMoreItems) {
      visibleItems.add({
        'title': 'المزيد',
        'icon': Icons.more_horiz,
        'isMore': true,
      });
    }

    final List<Widget> pages = allItems.map((item) => item['widget'] as Widget).toList();
    final List<BottomNavigationBarItem> navBarItems = visibleItems.map((item) =>
        BottomNavigationBarItem(
          icon: Icon(item['icon'] as IconData),
          label: item['title'] as String,
        )
    ).toList();

    final Widget currentPage = pages.elementAt(_selectedIndex);

    final int currentNavIndex = _selectedIndex < _VISIBLE_ITEMS_COUNT
        ? _selectedIndex
        : _VISIBLE_ITEMS_COUNT;


    return Scaffold(
      body: Center(
        child: currentPage,
      ),
      bottomNavigationBar: BottomNavigationBar(
        key: _bottomNavKey,
        items: navBarItems,
        currentIndex: currentNavIndex < navBarItems.length ? currentNavIndex : 0,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.grey,
        type: BottomNavigationBarType.fixed,

        onTap: (index) {
          if (hasMoreItems && index == _VISIBLE_ITEMS_COUNT) {
            _showPopupMenu(context, allItems.sublist(_VISIBLE_ITEMS_COUNT));
          } else {
            _onItemTapped(index, allItems, context);
          }
        },
      ),
    );
  }
}