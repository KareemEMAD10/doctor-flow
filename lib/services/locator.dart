import 'package:get_it/get_it.dart';
import 'api_service.dart';
import 'auth_service.dart';
import 'user_service.dart';
import 'appointment_service.dart';
import 'chat_service.dart';
import 'notification_service.dart';
import 'notes_service.dart';
import 'treatment_service.dart';
import 'nurse_log_service.dart';
import '../view_models/nurse_log_vm.dart';

GetIt locator = GetIt.instance;

void setupLocator() {

  if (!locator.isRegistered<AuthService>()) {
    locator.registerLazySingleton(() => AuthService());
  }

  if (!locator.isRegistered<UserService>()) {
    locator.registerLazySingleton<UserService>(() => UserService());
  }

  if (!locator.isRegistered<AppointmentService>()) {
    locator.registerLazySingleton(() => AppointmentService());
  }

  if (!locator.isRegistered<ChatService>()) {
    locator.registerLazySingleton(() => ChatService());
  }

  if (!locator.isRegistered<NotificationService>()) {
    locator.registerLazySingleton(() => NotificationService());
  }

  if (!locator.isRegistered<TreatmentService>()) {
    locator.registerLazySingleton(() => TreatmentService());
  }

  if (!locator.isRegistered<NotesService>()) {
    locator.registerLazySingleton<NotesService>(() => NotesService());
  }

  if (!locator.isRegistered<NurseLogService>()) {
    locator.registerLazySingleton<NurseLogService>(() => NurseLogService());
  }

  if (!locator.isRegistered<ApiService>()) {
    locator.registerLazySingleton(() => ApiService());
  }

  if (!locator.isRegistered<NurseLogViewModel>()) {
    locator.registerFactory<NurseLogViewModel>(() => NurseLogViewModel());
  }

  if (!locator.isRegistered<TreatmentService>()) {
    locator.registerLazySingleton(() => TreatmentService());
  }

}