import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:health_wellness/core/constants/app_constants.dart';
import 'package:health_wellness/models/medicine_model.dart';
import 'package:health_wellness/models/health_reading_model.dart';
import 'package:health_wellness/models/sleep_record_model.dart';
import 'package:health_wellness/models/chat_model.dart';
import 'package:health_wellness/models/location_model.dart';
import 'package:health_wellness/models/user_model.dart';
import 'package:health_wellness/models/appointment_model.dart';
import 'package:health_wellness/models/notification_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==================== MEDICINE OPERATIONS ====================

  // Add medicine
  Future<String> addMedicine(Medicine medicine) async {
    try {
      final docRef = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(medicine.userId)
          .collection(AppConstants.medicinesCollection)
          .add(medicine.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add medicine: $e');
    }
  }

  // Update medicine
  Future<void> updateMedicine(Medicine medicine) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(medicine.userId)
          .collection(AppConstants.medicinesCollection)
          .doc(medicine.id)
          .update(medicine.toMap());
    } catch (e) {
      throw Exception('Failed to update medicine: $e');
    }
  }

  // Delete medicine
  Future<void> deleteMedicine(String userId, String medicineId) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.medicinesCollection)
          .doc(medicineId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete medicine: $e');
    }
  }

  // Get user medicines
  Stream<List<Medicine>> getUserMedicines(String userId) {
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .collection(AppConstants.medicinesCollection)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs
            .map((doc) => Medicine.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Add medicine log
  Future<void> addMedicineLog(String userId, String medicineId,
      MedicineLog log) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.medicinesCollection)
          .doc(medicineId)
          .collection(AppConstants.medicineLogsCollection)
          .doc(log.id)
          .set(log.toMap());
    } catch (e) {
      throw Exception('Failed to add medicine log: $e');
    }
  }

  // Get medicine logs
  Stream<List<MedicineLog>> getMedicineLogs(String userId, String medicineId,
      {int limit = 30}) {
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .collection(AppConstants.medicinesCollection)
        .doc(medicineId)
        .collection(AppConstants.medicineLogsCollection)
        .orderBy('scheduledTime', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs
            .map((doc) => MedicineLog.fromMap(doc.data(), doc.id))
            .toList());
  }

  // ==================== HEALTH READINGS OPERATIONS ====================

  // Add health reading
  Future<String> addHealthReading(HealthReading reading) async {
    try {
      final docRef = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(reading.userId)
          .collection(AppConstants.healthReadingsCollection)
          .add(reading.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add health reading: $e');
    }
  }

  // Get health readings by type
  Stream<List<HealthReading>> getHealthReadings(String userId,
      String type, {
        DateTime? startDate,
        DateTime? endDate,
      }) {
    Query query = _firestore
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .collection(AppConstants.healthReadingsCollection)
        .where('type', isEqualTo: type);

    if (startDate != null) {
      query = query.where(
          'timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate));
    }
    if (endDate != null) {
      query = query.where(
          'timestamp', isLessThanOrEqualTo: Timestamp.fromDate(endDate));
    }

    return query
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs
            .map((doc) =>
            HealthReading.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  // Get latest health reading
  Future<HealthReading?> getLatestHealthReading(String userId,
      String type) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.healthReadingsCollection)
          .where('type', isEqualTo: type)
          .orderBy('timestamp', descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;

      return HealthReading.fromMap(
        snapshot.docs.first.data(),
        snapshot.docs.first.id,
      );
    } catch (e) {
      return null;
    }
  }

  // Delete health reading
  Future<void> deleteHealthReading(String userId, String readingId) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.healthReadingsCollection)
          .doc(readingId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete health reading: $e');
    }
  }

  // Get user health readings
  Future<List<Map<String, dynamic>>> getUserHealthReadings(String userId,
      {int limit = 30}) async {
    final snapshot = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .collection(AppConstants.healthReadingsCollection)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
  }

  // ==================== SLEEP RECORDS OPERATIONS ====================

  // Add sleep record
  Future<String> addSleepRecord(SleepRecord record) async {
    try {
      final docRef = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(record.userId)
          .collection(AppConstants.sleepRecordsCollection)
          .add(record.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add sleep record: $e');
    }
  }

  // Update sleep record
  Future<void> updateSleepRecord(SleepRecord record) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(record.userId)
          .collection(AppConstants.sleepRecordsCollection)
          .doc(record.id)
          .update(record.toMap());
    } catch (e) {
      throw Exception('Failed to update sleep record: $e');
    }
  }

  // Get sleep records
  Stream<List<SleepRecord>> getSleepRecords(String userId, {
    DateTime? startDate,
    DateTime? endDate,
  }) {
    Query query = _firestore
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .collection(AppConstants.sleepRecordsCollection);

    if (startDate != null) {
      query = query.where(
          'date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate));
    }
    if (endDate != null) {
      query =
          query.where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate));
    }

    return query
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs
            .map((doc) =>
            SleepRecord.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  // Get user sleep records
  Future<List<Map<String, dynamic>>> getUserSleepRecords(String userId,
      {int limit = 30}) async {
    final snapshot = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .collection(AppConstants.sleepRecordsCollection)
        .orderBy('date', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
  }

  // Delete sleep record
  Future<void> deleteSleepRecord(String userId, String recordId) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.sleepRecordsCollection)
          .doc(recordId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete sleep record: $e');
    }
  }

  // ==================== CHAT OPERATIONS ====================

  // Create or get chat
  Future<String> createChat(String userId1, String userId2,
      ParticipantInfo info1, ParticipantInfo info2) async {
    try {
      // Check if chat already exists
      final existingChat = await _firestore
          .collection(AppConstants.chatsCollection)
          .where('participants', arrayContains: userId1)
          .get();

      for (var doc in existingChat.docs) {
        final participants = List<String>.from(doc.data()['participants']);
        if (participants.contains(userId2)) {
          return doc.id;
        }
      }

      // Create new chat
      final chat = Chat(
        id: '${userId1}_$userId2',
        participants: [userId1, userId2],
        participantsInfo: {
          userId1: info1,
          userId2: info2,
        },
        unreadCount: {userId1: 0, userId2: 0},
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chat.id)
          .set(chat.toMap());

      return chat.id;
    } catch (e) {
      throw Exception('Failed to create chat: $e');
    }
  }

  // Send message
  Future<void> sendMessage(ChatMessage message) async {
    try {
      // Add message to subcollection
      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(message.chatId)
          .collection(AppConstants.messagesCollection)
          .doc(message.id)
          .set(message.toMap());

      // Update chat metadata
      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(message.chatId)
          .update({
        'lastMessage': message.text,
        'lastMessageTime': Timestamp.fromDate(message.timestamp),
      });

      // Increment unread count for other user
      final chatDoc = await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(message.chatId)
          .get();

      final chat = Chat.fromMap(chatDoc.data()!, chatDoc.id);
      final otherUserId = chat.participants.firstWhere((id) =>
      id != message.senderId);

      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(message.chatId)
          .update({
        'unreadCount.$otherUserId': FieldValue.increment(1),
      });
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  // Get messages stream
  Stream<List<ChatMessage>> getMessages(String chatId) {
    return _firestore
        .collection(AppConstants.chatsCollection)
        .doc(chatId)
        .collection(AppConstants.messagesCollection)
        .orderBy('timestamp', descending: true)
        .limit(100)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs
            .map((doc) => ChatMessage.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Get user chats
  Stream<List<Chat>> getUserChats(String userId) {
    return _firestore
        .collection(AppConstants.chatsCollection)
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs
            .map((doc) => Chat.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Mark messages as read
  Future<void> markMessagesAsRead(String chatId, String userId) async {
    try {
      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .update({
        'unreadCount.$userId': 0,
      });
    } catch (e) {
      throw Exception('Failed to mark messages as read: $e');
    }
  }

  // ==================== LOCATION & SOS OPERATIONS ====================

  // Update user location
  Future<void> updateUserLocation(String userId, LocationData location) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({
        'currentLocation': location.toMap(),
      });
    } catch (e) {
      throw Exception('Failed to update location: $e');
    }
  }

  // Save SOS alert
  Future<String> saveSOSAlert(SOSAlert alert) async {
    try {
      final docRef = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(alert.userId)
          .collection(AppConstants.sosHistoryCollection)
          .add(alert.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to save SOS alert: $e');
    }
  }

  // Get SOS history
  Stream<List<SOSAlert>> getSOSHistory(String userId) {
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .collection(AppConstants.sosHistoryCollection)
        .orderBy('triggeredAt', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs
            .map((doc) => SOSAlert.fromMap(doc.data(), doc.id))
            .toList());
  }

  // ==================== APPOINTMENT OPERATIONS ====================

  // Add appointment
  Future<String> addAppointment(AppointmentModel appointment) async {
    try {
      final docRef = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(appointment.userId)
          .collection('appointments')
          .add(appointment.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add appointment: $e');
    }
  }

  // Update appointment
  Future<void> updateAppointment(AppointmentModel appointment) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(appointment.userId)
          .collection('appointments')
          .doc(appointment.id)
          .update(appointment.toMap());
    } catch (e) {
      throw Exception('Failed to update appointment: $e');
    }
  }

  // Delete appointment
  Future<void> deleteAppointment(String userId, String appointmentId) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection('appointments')
          .doc(appointmentId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete appointment: $e');
    }
  }

  // Get user appointments
  Stream<List<AppointmentModel>> getUserAppointments(String userId) {
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .collection('appointments')
        .orderBy('date', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AppointmentModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Get upcoming appointments
  Stream<List<AppointmentModel>> getUpcomingAppointments(String userId) {
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .collection('appointments')
        .where('status', isEqualTo: 'upcoming')
        .where('date',
            isGreaterThanOrEqualTo: Timestamp.fromDate(DateTime.now()))
        .orderBy('date', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AppointmentModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Cancel appointment
  Future<void> cancelAppointment(String userId, String appointmentId) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection('appointments')
          .doc(appointmentId)
          .update({
        'status': 'cancelled',
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to cancel appointment: $e');
    }
  }

  // Complete appointment
  Future<void> completeAppointment(String userId, String appointmentId) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection('appointments')
          .doc(appointmentId)
          .update({
        'status': 'completed',
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to complete appointment: $e');
    }
  }

  // Approve appointment (for doctors)
  Future<void> approveAppointment(String userId, String appointmentId) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection('appointments')
          .doc(appointmentId)
          .update({
        'status': 'approved',
        'respondedAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to approve appointment: $e');
    }
  }

  // Reject appointment (for doctors)
  Future<void> rejectAppointment(String userId, String appointmentId) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection('appointments')
          .doc(appointmentId)
          .update({
        'status': 'rejected',
        'respondedAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to reject appointment: $e');
    }
  }

  // ==================== DOCTOR REQUESTS (ADMIN) ====================

  // Get pending doctor requests
  Stream<List<DoctorRequest>> getPendingDoctorRequests() {
    return _firestore
        .collection(AppConstants.doctorRequestsCollection)
        .where('status', isEqualTo: 'pending')
        .orderBy('requestedAt', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs
            .map((doc) => DoctorRequest.fromMap(doc.data()))
            .toList());
  }

  // Approve doctor request
  Future<void> approveDoctorRequest(String requestId, String userId,
      String adminId) async {
    try {
      await _firestore.runTransaction((transaction) async {
        // Update request status
        transaction.update(
          _firestore
              .collection(AppConstants.doctorRequestsCollection)
              .doc(requestId),
          {
            'status': 'approved',
            'reviewedAt': Timestamp.now(),
            'reviewedBy': adminId,
          },
        );

        // Update user role and verify doctor
        transaction.update(
          _firestore.collection(AppConstants.usersCollection).doc(userId),
          {
            'role': AppConstants.roleDoctor,
            'doctorInfo.isVerified': true,
            'doctorInfo.verifiedAt': Timestamp.now(),
            'updatedAt': Timestamp.now(),
          },
        );
      });
    } catch (e) {
      throw Exception('Failed to approve doctor request: $e');
    }
  }

  // Reject doctor request
  Future<void> rejectDoctorRequest(String requestId, String adminId,
      String reason) async {
    try {
      await _firestore
          .collection(AppConstants.doctorRequestsCollection)
          .doc(requestId)
          .update({
        'status': 'rejected',
        'reviewedAt': Timestamp.now(),
        'reviewedBy': adminId,
        'rejectionReason': reason,
      });
    } catch (e) {
      throw Exception('Failed to reject doctor request: $e');
    }
  }

  // ==================== DOCTOR-PATIENT CONNECTIONS ====================

  // Create connection request
  Future<void> createConnectionRequest(String patientId, String doctorId,
      String patientName, String doctorName) async {
    try {
      final connection = DoctorConnection(
        id: '${patientId}_$doctorId',
        patientId: patientId,
        doctorId: doctorId,
        patientName: patientName,
        doctorName: doctorName,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection(AppConstants.connectionsCollection)
          .doc(connection.id)
          .set(connection.toMap());
    } catch (e) {
      throw Exception('Failed to create connection request: $e');
    }
  }

  // Get doctor connections (for doctor)
  Stream<List<DoctorConnection>> getDoctorConnections(String doctorId) {
    return _firestore
        .collection(AppConstants.connectionsCollection)
        .where('doctorId', isEqualTo: doctorId)
        .where('status', isEqualTo: 'active')
        .orderBy('acceptedAt', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs
            .map((doc) => DoctorConnection.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Search doctors by email
  Future<UserModel?> searchDoctorByEmail(String email) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .where('email', isEqualTo: email)
          .where('role', isEqualTo: AppConstants.roleDoctor)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;

      return UserModel.fromMap(snapshot.docs.first.data());
    } catch (e) {
      return null;
    }
  }

  // ==================== NOTIFICATION OPERATIONS ====================

  // Add notification
  Future<String> addNotification(NotificationModel notification) async {
    try {
      final docRef = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(notification.userId)
          .collection('notifications')
          .add(notification.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add notification: $e');
    }
  }

  // Get user notifications
  Stream<List<NotificationModel>> getUserNotifications(String userId,
      {int limit = 50}) {
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .collection('notifications')
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => NotificationModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Mark notification as read
  Future<void> markNotificationAsRead(
      String userId, String notificationId) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection('notifications')
          .doc(notificationId)
          .update({'isRead': true});
    } catch (e) {
      throw Exception('Failed to mark notification as read: $e');
    }
  }

  // Mark all notifications as read
  Future<void> markAllNotificationsAsRead(String userId) async {
    try {
      final batch = _firestore.batch();
      final snapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection('notifications')
          .where('isRead', isEqualTo: false)
          .get();

      for (var doc in snapshot.docs) {
        batch.update(doc.reference, {'isRead': true});
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to mark all notifications as read: $e');
    }
  }

  // Delete notification
  Future<void> deleteNotification(String userId, String notificationId) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection('notifications')
          .doc(notificationId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete notification: $e');
    }
  }

  // Delete all notifications
  Future<void> deleteAllNotifications(String userId) async {
    try {
      final batch = _firestore.batch();
      final snapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection('notifications')
          .get();

      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to delete all notifications: $e');
    }
  }

  // Delete read notifications
  Future<void> deleteReadNotifications(String userId) async {
    try {
      final batch = _firestore.batch();
      final snapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection('notifications')
          .where('isRead', isEqualTo: true)
          .get();

      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to delete read notifications: $e');
    }
  }

  // Get unread notification count
  Future<int> getUnreadNotificationCount(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection('notifications')
          .where('isRead', isEqualTo: false)
          .get();

      return snapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }

  // Update user settings
  Future<void> updateUserSettings(String userId, UserSettings settings) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({
        'settings': settings.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update settings: $e');
    }
  }
}
