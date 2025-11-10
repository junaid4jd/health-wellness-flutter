import 'dart:async';
import 'package:flutter/material.dart';
import 'package:health_wellness/core/services/firestore_service.dart';
import 'package:health_wellness/models/appointment_model.dart';
import 'package:health_wellness/models/user_model.dart';

class AppointmentProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  UserModel? _currentUser;
  List<AppointmentModel> _appointments = [];
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription? _appointmentsSubscription;

  // Getters
  List<AppointmentModel> get appointments => _appointments;
  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  List<AppointmentModel> get upcomingAppointments {
    return _appointments
        .where((a) => a.status == 'approved' && a.date.isAfter(DateTime.now()))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  List<AppointmentModel> get pendingAppointments {
    return _appointments.where((a) => a.status == 'pending').toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  List<AppointmentModel> get rejectedAppointments {
    return _appointments.where((a) => a.status == 'rejected').toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  List<AppointmentModel> get completedAppointments {
    return _appointments.where((a) => a.status == 'completed').toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  List<AppointmentModel> get cancelledAppointments {
    return _appointments.where((a) => a.status == 'cancelled').toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  void updateUser(UserModel? user) {
    _currentUser = user;
    if (user != null) {
      _loadAppointments();
    } else {
      _appointmentsSubscription?.cancel();
      _appointments = [];
      notifyListeners();
    }
  }

  Future<void> _loadAppointments() async {
    if (_currentUser == null) return;

    _appointmentsSubscription?.cancel();
    _appointmentsSubscription = _firestoreService
        .getUserAppointments(_currentUser!.uid)
        .listen((appointments) {
      _appointments = appointments;
      _isLoading = false;
      notifyListeners();
    }, onError: (error) {
      _errorMessage = error.toString();
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> loadAppointments(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _appointmentsSubscription?.cancel();
      _appointmentsSubscription =
          _firestoreService.getUserAppointments(userId).listen((appointments) {
        _appointments = appointments;
        _isLoading = false;
        notifyListeners();
      });
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<bool> bookAppointment(AppointmentModel appointment) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestoreService.addAppointment(appointment);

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

  Future<bool> updateAppointment(AppointmentModel appointment) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestoreService.updateAppointment(appointment);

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

  Future<bool> cancelAppointment(String appointmentId) async {
    if (_currentUser == null) return false;

    try {
      await _firestoreService.cancelAppointment(
          _currentUser!.uid, appointmentId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> completeAppointment(String appointmentId) async {
    if (_currentUser == null) return false;

    try {
      await _firestoreService.completeAppointment(
          _currentUser!.uid, appointmentId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteAppointment(String appointmentId) async {
    if (_currentUser == null) return false;

    try {
      await _firestoreService.deleteAppointment(
          _currentUser!.uid, appointmentId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> approveAppointment(String appointmentId) async {
    if (_currentUser == null) return false;

    try {
      await _firestoreService.approveAppointment(
          _currentUser!.uid, appointmentId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> rejectAppointment(String appointmentId) async {
    if (_currentUser == null) return false;

    try {
      await _firestoreService.rejectAppointment(
          _currentUser!.uid, appointmentId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  AppointmentModel? getAppointmentById(String id) {
    try {
      return _appointments.firstWhere((a) => a.id == id);
    } catch (e) {
      return null;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _appointmentsSubscription?.cancel();
    super.dispose();
  }
}
