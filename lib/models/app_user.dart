import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String name;
  final String email;
  final String role;
  final String? phoneNumber;
  final String? photoUrl;
  final int? age;
  final String? doctorId;
  final String? nurseId;
  final String? specialization;
  final double? salary;
  final String? dob;
  final String? gender;
  final int? workingHoursWeekly;

  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.phoneNumber,
    this.photoUrl,
    this.age,
    this.doctorId,
    this.nurseId,
    this.specialization,
    this.salary,
    this.dob,
    this.gender,
    this.workingHoursWeekly,
  });


  factory AppUser.fromFirestore(DocumentSnapshot<Map<String, dynamic>> snapshot, [SnapshotOptions? options]) {
    Map<String, dynamic> data = snapshot.data() ?? {};
    return AppUser(
      uid: snapshot.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] ?? 'patient',


      phoneNumber: data['phone'] as String?,

      photoUrl: data['photoUrl'] as String?,
      age: data['age'] as int?,
      doctorId: data['doctor_id'] as String?,
      nurseId: data['nurse_id'] as String?,
      specialization: data['specialization'] as String?,


      salary: data['salary'] != null ? (data['salary'] as num).toDouble() : null,

      dob: data['dob'] as String?,
      gender: data['gender'] as String?,


      workingHoursWeekly: data['working_hours_weekly'] as int?,
    );
  }


  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role,
      'phone': phoneNumber,
      'photoUrl': photoUrl,
      'age': age,
      'doctor_id': doctorId,
      'nurse_id': nurseId,
      'specialization': specialization,
      'salary': salary,
      'dob': dob,
      'gender': gender,
      'working_hours_weekly': workingHoursWeekly,
    };
  }

  Map<String, dynamic> toFirestore([SetOptions? options]) {
    return toMap();
  }
}