import 'package:flutter/material.dart';
import 'package:health_wellness/core/services/auth_service.dart';
import 'package:health_wellness/models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _currentUser;
  bool _isLoading = true;
  String? _errorMessage;

  // Getters
  UserModel? get currentUser => _currentUser;

  bool get isLoading => _isLoading;

  bool get isAuthenticated => _currentUser != null;

  String? get errorMessage => _errorMessage;

  bool get isPatient => _currentUser?.role == 'patient';

  bool get isDoctor => _currentUser?.role == 'doctor';

  bool get isAdmin => _currentUser?.role == 'admin';

  AuthProvider() {
    _init();
  }

  // Initialize - check if user is logged in
  Future<void> _init() async {
    _isLoading = true;
    notifyListeners();

    try {
      print('AuthProvider: Initializing...');
      _currentUser = await _authService.getCurrentUserData();

      // If Firebase Auth user exists but Firestore document doesn't, create it
      if (_currentUser == null && _authService.currentUser != null) {
        print(
            'AuthProvider: User authenticated but no Firestore document found. Creating...');
        await _authService.ensureUserDocumentExists();
        _currentUser = await _authService.getCurrentUserData();
      }

      print('AuthProvider: User data loaded: ${_currentUser?.email}');
      _errorMessage = null;
    } catch (e) {
      print('AuthProvider: Error loading user data: $e');
      _errorMessage = 'Failed to load user data: $e';
    } finally {
      _isLoading = false;
      print(
          'AuthProvider: Initialization complete. Loading: $_isLoading, User: ${_currentUser?.email}');
      notifyListeners();
    }
  }

  // Sign up with email
  Future<bool> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String role,
    DoctorInfo? doctorInfo,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _currentUser = await _authService.signUpWithEmail(
        email: email,
        password: password,
        name: name,
        role: role,
        doctorInfo: doctorInfo,
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Sign in with email
  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _currentUser = await _authService.signInWithEmail(
        email: email,
        password: password,
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _authService.signOut();
      _currentUser = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Update profile
  Future<bool> updateProfile({
    String? name,
    int? age,
    String? gender,
    String? bloodGroup,
    List<String>? medicalConditions,
    List<EmergencyContact>? emergencyContacts,
    String? photoUrl,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _authService.updateUserProfile(
        name: name,
        age: age,
        gender: gender,
        bloodGroup: bloodGroup,
        medicalConditions: medicalConditions,
        emergencyContacts: emergencyContacts,
        photoUrl: photoUrl,
      );

      // Reload user data
      _currentUser = await _authService.getCurrentUserData();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Update settings
  Future<bool> updateSettings(UserSettings settings) async {
    try {
      await _authService.updateUserSettings(settings);

      // Update local user data
      if (_currentUser != null) {
        _currentUser = _currentUser!.copyWith(settings: settings);
        notifyListeners();
      }

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Send password reset email
  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      await _authService.sendPasswordResetEmail(email);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Reload user data
  Future<void> reloadUser() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _currentUser = await _authService.getCurrentUserData();

      // If still null, try to create the document
      if (_currentUser == null && _authService.currentUser != null) {
        print('AuthProvider: Attempting to create missing user document...');
        await _authService.ensureUserDocumentExists();
        _currentUser = await _authService.getCurrentUserData();
      }

      _isLoading = false;

      if (_currentUser == null) {
        _errorMessage =
            'Could not load user profile. Please try logging in again.';
      }

      notifyListeners();
    } catch (e) {
      print('Error reloading user: $e');
      _errorMessage = 'Error: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Set static admin user (bypasses Firebase auth)
  void setStaticAdminUser(UserModel adminUser) {
    _currentUser = adminUser;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    await _authService.resetPassword(email);
  }
}
