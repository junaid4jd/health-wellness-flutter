import 'dart:async';
import 'package:flutter/material.dart';
import 'package:health_wellness/core/services/firestore_service.dart';
import 'package:health_wellness/models/sleep_record_model.dart';
import 'package:health_wellness/models/user_model.dart';

class SleepProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  UserModel? _currentUser;
  List<SleepRecord> _sleepRecords = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<SleepRecord> get sleepRecords => _sleepRecords;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Get latest sleep record
  SleepRecord? get latestSleepRecord {
    if (_sleepRecords.isEmpty) return null;
    final sorted = List<SleepRecord>.from(_sleepRecords)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted.first;
  }

  void updateUser(UserModel? user) {
    _currentUser = user;
    if (user != null) {
      _loadSleepRecords();
    } else {
      _sleepRecords = [];
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load sleep records (public method)
  Future<void> loadSleepRecords(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final records = await _firestoreService.getUserSleepRecords(userId);
      _sleepRecords = records
          .map((r) => SleepRecord.fromMap(r, r['id'] as String))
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

  // Load sleep records (private)
  Future<void> _loadSleepRecords() async {
    if (_currentUser == null) return;

    _isLoading = true;
    notifyListeners();

    _firestoreService.getSleepRecords(_currentUser!.uid).listen(
      (records) {
        _sleepRecords = records;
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

  Future<bool> addSleepRecord(SleepRecord record) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestoreService.addSleepRecord(record);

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
