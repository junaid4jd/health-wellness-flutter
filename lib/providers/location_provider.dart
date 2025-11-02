import 'package:flutter/material.dart';
import 'package:health_wellness/core/services/firestore_service.dart';
import 'package:health_wellness/models/location_model.dart';
import 'package:health_wellness/models/user_model.dart';

class LocationProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  UserModel? _currentUser;
  LocationData? _currentLocation;
  bool _isSharing = false;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  LocationData? get currentLocation => _currentLocation;

  bool get isSharing => _isSharing;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  void updateUser(UserModel? user) {
    _currentUser = user;
    _isSharing = user?.settings?.locationSharing ?? false;
  }

  Future<bool> updateLocation(LocationData location) async {
    if (_currentUser == null) return false;

    try {
      _currentLocation = location;
      notifyListeners();

      if (_isSharing) {
        await _firestoreService.updateUserLocation(_currentUser!.uid, location);
      }

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> triggerSOS(SOSAlert alert) async {
    try {
      await _firestoreService.saveSOSAlert(alert);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  void toggleLocationSharing() {
    _isSharing = !_isSharing;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
