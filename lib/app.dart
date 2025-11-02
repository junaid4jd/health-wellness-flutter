import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:health_wellness/core/theme/app_theme.dart';
import 'package:health_wellness/providers/auth_provider.dart';
import 'package:health_wellness/screens/splash/splash_screen.dart';
import 'package:health_wellness/screens/onboarding/onboarding_screen.dart';
import 'package:health_wellness/screens/auth/login_screen.dart';
import 'package:health_wellness/screens/auth/register_screen.dart';
import 'package:health_wellness/screens/auth/role_selection_screen.dart';
import 'package:health_wellness/screens/home/patient_home_screen.dart';
import 'package:health_wellness/screens/home/doctor_home_screen.dart';
import 'package:health_wellness/screens/home/admin_home_screen.dart';

class HealthWellnessApp extends StatelessWidget {
  const HealthWellnessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        return MaterialApp(
          title: 'Health & Wellness',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: authProvider.currentUser?.settings?.darkMode == true
              ? ThemeMode.dark
              : ThemeMode.light,
          home: _getInitialScreen(authProvider),
          routes: {
            '/splash': (context) => const SplashScreen(),
            '/onboarding': (context) => const OnboardingScreen(),
            '/role-selection': (context) => const RoleSelectionScreen(),
            '/login': (context) => const LoginScreen(),
            '/register': (context) => const RegisterScreen(),
            '/patient-home': (context) => const PatientHomeScreen(),
            '/doctor-home': (context) => const DoctorHomeScreen(),
            '/admin-home': (context) => const AdminHomeScreen(),
          },
        );
      },
    );
  }

  Widget _getInitialScreen(AuthProvider authProvider) {
    // Show splash screen while loading
    if (authProvider.isLoading) {
      return const SplashScreen();
    }

    // If user is not authenticated, show onboarding/login
    if (!authProvider.isAuthenticated) {
      return const OnboardingScreen();
    }

    // Route based on user role
    final user = authProvider.currentUser;
    if (user == null) return const LoginScreen();

    switch (user.role) {
      case 'patient':
        return const PatientHomeScreen();
      case 'doctor':
        return const DoctorHomeScreen();
      case 'admin':
        return const AdminHomeScreen();
      default:
        return const LoginScreen();
    }
  }
}
