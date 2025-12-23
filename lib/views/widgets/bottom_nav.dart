import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final String role;
  final Function(int) onTap;

  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.role,
    required this.onTap,
  });

  List<BottomNavigationBarItem> getNavItems(String role) {
    return const [
      BottomNavigationBarItem(
        icon: Icon(Icons.home),
        label: 'الرئيسية',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.person_outline),
        label: 'البروفايل',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.notifications_none),
        label: 'الإشعارات',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.chat_bubble_outline),
        label: 'الدردشة',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.grey,
      showUnselectedLabels: true,
      items: getNavItems(role),
    );
  }
}