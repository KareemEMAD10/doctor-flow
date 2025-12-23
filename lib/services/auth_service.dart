import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? getCurrentFirebaseUser() {
    return _auth.currentUser;
  }

  Future<AppUser?> getAppUser(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        return AppUser.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting AppUser: $e');
      return null;
    }
  }

  Future<AppUser?> signIn({required String email, required String password}) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (credential.user != null) {
        return await getAppUser(credential.user!.uid);
      }
      return null;
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException during signIn: ${e.code}');
      rethrow;
    }
  }

  Future<AppUser?> signUp({required String email, required String password, required AppUser user}) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        AppUser newUser = AppUser(
          uid: credential.user!.uid,
          name: user.name,
          email: user.email,
          role: user.role,
          phoneNumber: user.phoneNumber,
          specialization: user.specialization,
          gender: user.gender,
        );

        await _db.collection('users').doc(newUser.uid).set(newUser.toMap());
        return newUser;
      }
      return null;
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException during signUp: ${e.code}');
      rethrow;
    }
  }


  Future<void> signOut() async {
    await _auth.signOut();
  }
}