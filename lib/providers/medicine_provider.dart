import 'dart:async';
import 'package:flutter/material.dart';
import 'package:health_wellness/core/services/firestore_service.dart';
import 'package:health_wellness/models/medicine_model.dart';
import 'package:health_wellness/models/user_model.dart';

class MedicineProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  UserModel? _currentUser;
  List<Medicine> _medicines = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<Medicine> get medicines => _medicines;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  // Update user (called from main.dart proxy)
  void updateUser(UserModel? user) {
    _currentUser = user;
    if (user != null) {
      _loadMedicines();
    }
  }

  // Load user medicines (public method for manual calls)
  Future<void> loadMedicines(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _firestoreService.getUserMedicines(userId).listen(
        (medicines) {
          _medicines = medicines;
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
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load user medicines (private - called automatically)
  Future<void> _loadMedicines() async {
    if (_currentUser == null) return;

    _isLoading = true;
    notifyListeners();

    _firestoreService.getUserMedicines(_currentUser!.uid).listen(
      (medicines) {
        _medicines = medicines;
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
  }

  // Add medicine
  Future<bool> addMedicine(Medicine medicine) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestoreService.addMedicine(medicine);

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

  // Update medicine
  Future<bool> updateMedicine(Medicine medicine) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestoreService.updateMedicine(medicine);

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

  // Delete medicine
  Future<bool> deleteMedicine(String medicineId) async {
    if (_currentUser == null) return false;

    try {
      await _firestoreService.deleteMedicine(_currentUser!.uid, medicineId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Add medicine log (mark as taken/missed/skipped)
  Future<bool> addMedicineLog(String medicineId, MedicineLog log) async {
    if (_currentUser == null) return false;

    try {
      await _firestoreService.addMedicineLog(
          _currentUser!.uid, medicineId, log);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
