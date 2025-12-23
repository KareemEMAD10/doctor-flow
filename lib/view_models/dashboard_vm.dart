import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../services/user_service.dart';
import 'package:flutter/foundation.dart';

class DashboardViewModel with ChangeNotifier {
  final UserService _userService = UserService();
  bool _isLoadingUsers = false;
  List<AppUser> _allUsers = [];
  int _unreadNotifications = 0;
  bool get isLoadingUsers => _isLoadingUsers;
  List<AppUser> get allUsers => _allUsers;
  int get unreadNotifications => _unreadNotifications;

  DashboardViewModel() {
    fetchAllUsers();
  }

  Future<void> fetchAllUsers() async {
    _isLoadingUsers = true;
    notifyListeners();
    try {
      final doctorsFuture = _userService.getUsers(role: 'doctor').first;
      final nursesFuture = _userService.getUsers(role: 'nurse').first;
      final patientsFuture = _userService.getUsers(role: 'patient').first;
      final List<List<AppUser>> results = await Future.wait([
        doctorsFuture,
        nursesFuture,
        patientsFuture,
      ]);

      _allUsers = results.expand((list) => list).toList();

    } catch (e) {
      debugPrint('Error fetching all users for dashboard: $e');
      _allUsers = [];
    } finally {
      _isLoadingUsers = false;
      notifyListeners();
    }
  }

  Future<String?> updateStaffSalaryAndHours(String userId, double newSalary, int newHours) async {
    try {
      await _userService.updateUserData(userId, {
        'salary': newSalary,
        'working_hours_weekly': newHours,
      });
      await fetchAllUsers();
      return null;
    } catch (e) {
      return 'فشل تحديث بيانات الموظف: $e';
    }
  }
}