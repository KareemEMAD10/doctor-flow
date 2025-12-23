import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';
import 'package:flutter/foundation.dart';

class UserService {
  final CollectionReference _usersCollection = FirebaseFirestore.instance.collection('users');

  final CollectionReference<AppUser> _usersCollectionWithConverter =
  FirebaseFirestore.instance.collection('users').withConverter<AppUser>(
    fromFirestore: (snapshot, _) => AppUser.fromFirestore(snapshot),
    toFirestore: (user, _) => user.toFirestore(),
  );

  Future<AppUser?> getUser(String uid) async {
    final doc = await _usersCollectionWithConverter.doc(uid).get();
    if (doc.exists) {
      return doc.data();
    }
    return null;
  }

  Future<AppUser?> getUserById(String uid) async {
    return await getUser(uid);
  }

  Future<void> updateUserData(String uid, Map<String, dynamic> data) async {
    try {
      await _usersCollection.doc(uid).update(data);
    } catch (e) {
      debugPrint('Error updating user data for $uid: $e');
      rethrow;
    }
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    return updateUserData(uid, data);
  }

  Future<void> deleteUser(String uid) async {
    try {
      await _usersCollection.doc(uid).delete();
    } catch (e) {
      debugPrint('Error deleting user $uid: $e');
      rethrow;
    }
  }

  Stream<List<AppUser>> getUsers({required String role}) {

    Query<AppUser> query = _usersCollectionWithConverter;
    query = query.where('role', isEqualTo: role);
    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => doc.data()).toList();
    });
  }

  Stream<List<AppUser>> getDoctors() {
    return getUsers(role: 'doctor');
  }

  Stream<List<AppUser>> getUsersByRole(String role) {
    return getUsers(role: role);
  }

  Stream<List<AppUser>> getNurses() {
    return getUsers(role: 'nurse');
  }
}