import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../core/app_colors.dart';
import '../views/auth/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart' as FBAuth;

class AuthViewModel with ChangeNotifier {
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();
  final FBAuth.FirebaseAuth _firebaseAuth = FBAuth.FirebaseAuth.instance;
  AppUser? _currentUser;

  bool _isLoading = false;
  String? _errorMessage;
  String? _role;

  AppUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get role => _role;

  AuthViewModel() {
    _initUser();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<void> _initUser() async {
    _setLoading(true);

    final firebaseUser = _authService.getCurrentFirebaseUser();
    if (firebaseUser != null) {
      await fetchUser(firebaseUser.uid);
    } else {
      _setLoading(false);
    }
  }

  Future<void> fetchUser(String uid) async {
    try {
      final user = await _userService.getUser(uid);
      _currentUser = user;
      if (user != null) {
        _role = user.role;
      } else {
        _role = null;
      }
    } catch (e) {
      print("Error fetching user data: $e");
      _role = null;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signIn(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;
    notifyListeners();

    try {
      final firebaseUser = await _authService.signIn(email: email, password: password);
      if (firebaseUser != null) {
        _currentUser = firebaseUser;
        _role = firebaseUser.role;
      }
      _setLoading(false);
      return _currentUser != null;
    } catch (e) {
      _errorMessage = 'فشل تسجيل الدخول. تأكد من البيانات.';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> signUp({required String email, required String password, required AppUser user}) async {
    _setLoading(true);
    _errorMessage = null;
    notifyListeners();

    try {
      final newUser = await _authService.signUp(email: email, password: password, user: user);
      if (newUser != null) {
        _currentUser = newUser;
        _role = newUser.role;
      }
      _setLoading(false);
      return newUser != null;
    } catch (e) {
      _errorMessage = 'فشل في إنشاء الحساب. قد يكون البريد الإلكتروني مستخدماً.';
      _setLoading(false);
      return false;
    }
  }

  Future<void> updateUserProfile(Map<String, dynamic> data, BuildContext context) async {
    if (currentUser == null || _firebaseAuth.currentUser == null) return;

    _setLoading(true);

    try {
      if (data.containsKey('name') && data['name'] != currentUser!.name) {
        await _firebaseAuth.currentUser!.updateDisplayName(data['name']);
      }

      await _userService.updateUser(currentUser!.uid, data);
      await fetchUser(currentUser!.uid);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حفظ الملف الشخصي بنجاح!')),
        );
      }

    } on Exception catch (e) {
      print("Error updating user profile: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل التحديث: $e')),
        );
      }
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد من رغبتك في تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('تسجيل خروج', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    ) ?? false;

    if (shouldLogout) {
      await _authService.signOut();
      _currentUser = null;
      _role = null;
      _setLoading(false);

      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
              (Route<dynamic> route) => false,
        );
      }
      notifyListeners();
    }
  }
}