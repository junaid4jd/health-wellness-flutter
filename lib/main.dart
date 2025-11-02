import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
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

  // Initialize Firebase
  await Firebase.initializeApp();

  // Initialize NotificationService
  await NotificationService().initialize();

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
