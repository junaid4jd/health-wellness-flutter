import 'package:cloud_firestore/cloud_firestore.dart';

class AppointmentModel {
  final String id;
  final String userId;
  final String? doctorId;
  final String doctorName;
  final String specialty;
  final DateTime date;
  final String time;
  final String status; // pending, approved, rejected, completed, cancelled
  final String type; // check-up, follow-up, consultation, emergency
  final String location;
  final String? notes;
  final String? reason;
  final String? patientName;
  final String? patientEmail;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? respondedAt;

  AppointmentModel({
    required this.id,
    required this.userId,
    this.doctorId,
    required this.doctorName,
    required this.specialty,
    required this.date,
    required this.time,
    required this.status,
    required this.type,
    required this.location,
    this.notes,
    this.reason,
    this.patientName,
    this.patientEmail,
    required this.createdAt,
    this.updatedAt,
    this.respondedAt,
  });

  // Convert to map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'specialty': specialty,
      'date': Timestamp.fromDate(date),
      'time': time,
      'status': status,
      'type': type,
      'location': location,
      'notes': notes,
      'reason': reason,
      'patientName': patientName,
      'patientEmail': patientEmail,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'respondedAt':
          respondedAt != null ? Timestamp.fromDate(respondedAt!) : null,
    };
  }

  // Create from Firestore map
  factory AppointmentModel.fromMap(Map<String, dynamic> map, String id) {
    return AppointmentModel(
      id: id,
      userId: map['userId'] ?? '',
      doctorId: map['doctorId'],
      doctorName: map['doctorName'] ?? '',
      specialty: map['specialty'] ?? '',
      date: (map['date'] as Timestamp).toDate(),
      time: map['time'] ?? '',
      status: map['status'] ?? 'pending',
      type: map['type'] ?? '',
      location: map['location'] ?? '',
      notes: map['notes'],
      reason: map['reason'],
      patientName: map['patientName'],
      patientEmail: map['patientEmail'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] as Timestamp).toDate()
          : null,
      respondedAt: map['respondedAt'] != null
          ? (map['respondedAt'] as Timestamp).toDate()
          : null,
    );
  }

  // Copy with
  AppointmentModel copyWith({
    String? id,
    String? userId,
    String? doctorId,
    String? doctorName,
    String? specialty,
    DateTime? date,
    String? time,
    String? status,
    String? type,
    String? location,
    String? notes,
    String? reason,
    String? patientName,
    String? patientEmail,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? respondedAt,
  }) {
    return AppointmentModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      doctorId: doctorId ?? this.doctorId,
      doctorName: doctorName ?? this.doctorName,
      specialty: specialty ?? this.specialty,
      date: date ?? this.date,
      time: time ?? this.time,
      status: status ?? this.status,
      type: type ?? this.type,
      location: location ?? this.location,
      notes: notes ?? this.notes,
      reason: reason ?? this.reason,
      patientName: patientName ?? this.patientName,
      patientEmail: patientEmail ?? this.patientEmail,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      respondedAt: respondedAt ?? this.respondedAt,
    );
  }
}
