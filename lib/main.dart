import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'core/app_theme.dart';
import 'views/animated_splash_screen.dart';
import 'view_models/auth_vm.dart';
import 'view_models/dashboard_vm.dart';
import 'view_models/appointment_vm.dart';
import 'view_models/chat_vm.dart';
import 'view_models/treatment_vm.dart';
import 'view_models/nurse_log_vm.dart';
import 'view_models/notes_vm.dart';
import 'view_models/admin_vm.dart';
import 'view_models/theme_vm.dart';
import 'firebase_options.dart';
import 'services/locator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Error initializing Firebase: $e");
  }
  setupLocator();
  runApp(const ClinicApp());
}

class ClinicApp extends StatelessWidget {
  const ClinicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => DashboardViewModel()),
        ChangeNotifierProvider(create: (_) => ThemeViewModel()),
        ChangeNotifierProvider(create: (_) => AppointmentViewModel()),
        ChangeNotifierProvider(create: (_) => ChatViewModel()),
        ChangeNotifierProvider(create: (_) => TreatmentViewModel()),
        ChangeNotifierProvider(create: (_) => NurseLogViewModel()),
        ChangeNotifierProvider(create: (_) => NotesViewModel()),
        ChangeNotifierProvider(create: (_) => AdminViewModel()),
      ],

      child: Consumer<ThemeViewModel>(
        builder: (context, themeVm, child) {
          return MaterialApp(
            title: 'Clinic Management System',
            debugShowCheckedModeBanner: false,

            theme: appTheme(),
            darkTheme: darkAppTheme(),
            themeMode: themeVm.themeMode,
            home: const AnimatedSplashScreen(),
          );
        },
      ),
    );
  }
}