import 'dart:async';
import 'package:flutter/material.dart';
import 'package:health_wellness/core/services/firestore_service.dart';
import 'package:health_wellness/core/services/notification_service.dart';
import 'package:health_wellness/models/notification_model.dart';
import 'package:health_wellness/models/user_model.dart';

class NotificationProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final NotificationService _notificationService = NotificationService();

  UserModel? _currentUser;
  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription<List<NotificationModel>>? _notificationsSubscription;

  // Notification settings
  bool _notificationsEnabled = true;
  bool _medicineReminders = true;
  bool _healthAlerts = true;
  bool _appointmentReminders = true;
  bool _chatNotifications = true;

  // Getters
  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  // Settings getters
  bool get notificationsEnabled => _notificationsEnabled;

  bool get medicineReminders => _medicineReminders;

  bool get healthAlerts => _healthAlerts;

  bool get appointmentReminders => _appointmentReminders;

  bool get chatNotifications => _chatNotifications;

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  List<NotificationModel> get unreadNotifications =>
      _notifications.where((n) => !n.isRead).toList();

  // Update user and load notifications
  void updateUser(UserModel? user) {
    _currentUser = user;
    if (user != null) {
      _loadSettings(user);
      _loadNotifications();
    } else {
      _notificationsSubscription?.cancel();
      _notifications = [];
      notifyListeners();
    }
  }

  void _loadSettings(UserModel user) {
    _notificationsEnabled = user.settings?.notificationsEnabled ?? true;
    _medicineReminders = user.settings?.medicineReminders ?? true;
    _healthAlerts = user.settings?.healthAlerts ?? true;
    // Load other settings as needed
    notifyListeners();
  }

  // Load notifications from Firestore
  Future<void> _loadNotifications() async {
    if (_currentUser == null) return;

    _isLoading = true;
    notifyListeners();

    _notificationsSubscription?.cancel();
    _notificationsSubscription =
        _firestoreService.getUserNotifications(_currentUser!.uid).listen(
      (notifications) {
        _notifications = notifications;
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

  // Add a notification
  Future<void> addNotification({
    required String title,
    required String message,
    required String type,
    Map<String, dynamic>? data,
    String? actionUrl,
    bool showLocalNotification = true,
  }) async {
    if (_currentUser == null) return;

    // Check if notifications are enabled for this type
    if (!_shouldShowNotification(type)) return;

    try {
      final notification = NotificationModel(
        id: '',
        // Will be auto-generated
        userId: _currentUser!.uid,
        title: title,
        message: message,
        type: type,
        timestamp: DateTime.now(),
        isRead: false,
        data: data,
        actionUrl: actionUrl,
      );

      // Save to Firestore
      await _firestoreService.addNotification(notification);

      // Show local notification if enabled
      if (showLocalNotification && _notificationsEnabled) {
        await _notificationService.showNotification(
          title: title,
          body: message,
          payload: type,
        );
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  bool _shouldShowNotification(String type) {
    if (!_notificationsEnabled) return false;

    switch (type) {
      case 'medicine':
        return _medicineReminders;
      case 'health':
        return _healthAlerts;
      case 'appointment':
        return _appointmentReminders;
      case 'chat':
        return _chatNotifications;
      default:
        return true;
    }
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    if (_currentUser == null) return;

    try {
      await _firestoreService.markNotificationAsRead(
        _currentUser!.uid,
        notificationId,
      );
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Mark all as read
  Future<void> markAllAsRead() async {
    if (_currentUser == null) return;

    try {
      await _firestoreService.markAllNotificationsAsRead(_currentUser!.uid);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Delete notification
  Future<void> deleteNotification(String notificationId) async {
    if (_currentUser == null) return;

    try {
      await _firestoreService.deleteNotification(
        _currentUser!.uid,
        notificationId,
      );
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Delete all notifications
  Future<void> clearAllNotifications() async {
    if (_currentUser == null) return;

    try {
      await _firestoreService.deleteAllNotifications(_currentUser!.uid);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Delete read notifications
  Future<void> clearReadNotifications() async {
    if (_currentUser == null) return;

    try {
      await _firestoreService.deleteReadNotifications(_currentUser!.uid);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Get notifications by type
  List<NotificationModel> getNotificationsByType(String type) {
    return _notifications.where((n) => n.type == type).toList();
  }

  // Update notification settings
  Future<void> updateNotificationSettings({
    bool? notificationsEnabled,
    bool? medicineReminders,
    bool? healthAlerts,
    bool? appointmentReminders,
    bool? chatNotifications,
  }) async {
    if (notificationsEnabled != null) {
      _notificationsEnabled = notificationsEnabled;
    }
    if (medicineReminders != null) {
      _medicineReminders = medicineReminders;
    }
    if (healthAlerts != null) {
      _healthAlerts = healthAlerts;
    }
    if (appointmentReminders != null) {
      _appointmentReminders = appointmentReminders;
    }
    if (chatNotifications != null) {
      _chatNotifications = chatNotifications;
    }

    notifyListeners();

    // TODO: Save settings to Firestore/UserModel
  }

  // Helper methods for creating specific notification types
  Future<void> createMedicineNotification(
      String medicineName, String dosage) async {
    await addNotification(
      title: '💊 Medicine Reminder',
      message: 'Time to take $medicineName ($dosage)',
      type: 'medicine',
      data: {'medicine': medicineName, 'dosage': dosage},
    );
  }

  Future<void> createAppointmentNotification(
      String doctorName, String time) async {
    await addNotification(
      title: '📅 Appointment Reminder',
      message: 'Appointment with $doctorName at $time',
      type: 'appointment',
      data: {'doctor': doctorName, 'time': time},
    );
  }

  Future<void> createHealthAlertNotification(
      String reading, String severity) async {
    await addNotification(
      title: '🩺 Health Alert',
      message: '$reading - $severity level detected',
      type: 'health',
      data: {'reading': reading, 'severity': severity},
    );
  }

  Future<void> createChatNotification(String senderName, String message) async {
    await addNotification(
      title: '💬 New Message from $senderName',
      message: message,
      type: 'chat',
      data: {'sender': senderName},
    );
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _notificationsSubscription?.cancel();
    super.dispose();
  }
}
