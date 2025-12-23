import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_user.dart';

class AdminViewModel with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setErrorMessage(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  Future<void> addUser(AppUser newUser, String password) async {
    _setLoading(true);
    _setErrorMessage(null);

    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: newUser.email,
        password: password,
      );

      final uid = userCredential.user!.uid;
      final userMap = newUser.toMap();
      userMap['uid'] = uid;

      await _firestore.collection('users').doc(uid).set(userMap);

      _setLoading(false);
    } on FirebaseAuthException catch (e) {
      String msg = 'حدث خطأ في إنشاء الحساب.';
      if (e.code == 'weak-password') {
        msg = 'كلمة المرور ضعيفة جداً.';
      } else if (e.code == 'email-already-in-use') {
        msg = 'البريد الإلكتروني مستخدم بالفعل.';
      }
      _setErrorMessage(msg);
      _setLoading(false);
      rethrow;
    } catch (e) {
      _setErrorMessage('فشل إضافة المستخدم: ${e.toString()}');
      _setLoading(false);
      rethrow;
    }
  }

  Future<void> deleteUser(String uid) async {
    _setLoading(true);
    _setErrorMessage(null);

    try {
      await _firestore.collection('users').doc(uid).delete();
      _setLoading(false);
    } catch (e) {
      _setErrorMessage('فشل حذف المستخدم: ${e.toString()}');
      _setLoading(false);
      rethrow;
    }
  }

  Future<void> updateUserDetails(String uid, Map<String, dynamic> updates) async {
    _setLoading(true);
    _setErrorMessage(null);

    try {
      await _firestore.collection('users').doc(uid).update(updates);
      _setLoading(false);
    } catch (e) {
      _setErrorMessage('فشل تحديث بيانات المستخدم: ${e.toString()}');
      _setLoading(false);
      rethrow;
    }
  }
}