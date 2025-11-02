import 'dart:async';
import 'package:flutter/material.dart';
import 'package:health_wellness/core/services/firestore_service.dart';
import 'package:health_wellness/models/health_reading_model.dart';
import 'package:health_wellness/models/user_model.dart';

class HealthProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  UserModel? _currentUser;
  List<HealthReading> _bpReadings = [];
  List<HealthReading> _sugarReadings = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<HealthReading> get bpReadings => _bpReadings;

  List<HealthReading> get sugarReadings => _sugarReadings;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  HealthReading? get latestBPReading {
    if (_bpReadings.isEmpty) return null;
    _bpReadings.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return _bpReadings.first;
  }

  HealthReading? get latestSugarReading {
    if (_sugarReadings.isEmpty) return null;
    _sugarReadings.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return _sugarReadings.first;
  }

  void updateUser(UserModel? user) {
    _currentUser = user;
    if (user != null) {
      _loadReadings();
    } else {
      _bpReadings = [];
      _sugarReadings = [];
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadReadings() async {
    if (_currentUser == null) return;

    _isLoading = true;
    notifyListeners();

    // Load BP readings
    _firestoreService
        .getHealthReadings(_currentUser!.uid, 'bp').listen(
      (readings) {
        _bpReadings = readings;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = error.toString();
        _isLoading = false;
        notifyListeners();
      },
    );

    // Load Sugar readings
    _firestoreService
        .getHealthReadings(_currentUser!.uid, 'sugar').listen(
      (readings) {
        _sugarReadings = readings;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = error.toString();
        notifyListeners();
      },
    );
  }

  Future<void> loadHealthReadings(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final readings = await _firestoreService.getUserHealthReadings(userId);

      // Convert maps to HealthReading objects and separate by type
      _bpReadings = readings
          .where((r) => r['type'] == 'bp')
          .map((r) => HealthReading.fromMap(r, r['id'] as String))
          .toList();
      _sugarReadings = readings
          .where((r) => r['type'] == 'sugar')
          .map((r) => HealthReading.fromMap(r, r['id'] as String))
          .toList();

      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }


  Future<bool> addReading(HealthReading reading) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestoreService.addHealthReading(reading);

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

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
