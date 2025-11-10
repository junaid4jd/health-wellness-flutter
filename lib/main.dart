import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:health_wellness/firebase_options.dart';
import 'package:health_wellness/app.dart';
import 'package:health_wellness/providers/auth_provider.dart';
import 'package:health_wellness/providers/medicine_provider.dart';
import 'package:health_wellness/providers/health_provider.dart';
import 'package:health_wellness/providers/sleep_provider.dart';
import 'package:health_wellness/providers/chat_provider.dart';
import 'package:health_wellness/providers/location_provider.dart';
import 'package:health_wellness/providers/appointment_provider.dart';
import 'package:health_wellness/providers/notification_provider.dart';
import 'package:health_wellness/core/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Initialize Firebase with options
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    print('Firebase initialization error: $e');
    // Continue anyway - app can still work in offline mode or without Firebase features
  }

  try {
    // Initialize NotificationService
    await NotificationService().initialize();
  } catch (e) {
    print('Notification service initialization error: $e');
    // Continue anyway - notifications are not critical for app startup
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProxyProvider<AuthProvider, MedicineProvider>(
          create: (_) => MedicineProvider(),
          update: (_, auth, previous) =>
              previous!..updateUser(auth.currentUser),
        ),
        ChangeNotifierProxyProvider<AuthProvider, HealthProvider>(
          create: (_) => HealthProvider(),
          update: (_, auth, previous) =>
              previous!..updateUser(auth.currentUser),
        ),
        ChangeNotifierProxyProvider<AuthProvider, SleepProvider>(
          create: (_) => SleepProvider(),
          update: (_, auth, previous) =>
              previous!..updateUser(auth.currentUser),
        ),
        ChangeNotifierProxyProvider<AuthProvider, ChatProvider>(
          create: (_) => ChatProvider(),
          update: (_, auth, previous) =>
              previous!..updateUser(auth.currentUser),
        ),
        ChangeNotifierProxyProvider<AuthProvider, LocationProvider>(
          create: (_) => LocationProvider(),
          update: (_, auth, previous) =>
              previous!..updateUser(auth.currentUser),
        ),
        ChangeNotifierProxyProvider<AuthProvider, AppointmentProvider>(
          create: (_) => AppointmentProvider(),
          update: (_, auth, previous) =>
              previous!..updateUser(auth.currentUser),
        ),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: const HealthWellnessApp(),
    );
  }
}
