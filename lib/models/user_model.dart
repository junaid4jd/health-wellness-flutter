import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String name;
  final String role; // 'patient', 'doctor', 'admin'
  final bool isApproved;
  final DateTime createdAt;
  final int? age;
  final String? gender;
  final String? bloodGroup;
  final String? photoUrl;
  final List<String>? medicalConditions;
  final List<EmergencyContact>? emergencyContacts;
  final UserSettings? settings;
  final DoctorInfo? doctorInfo; // Only for doctors
  final DateTime? updatedAt;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.role,
    this.isApproved = false,
    required this.createdAt,
    this.age,
    this.gender,
    this.bloodGroup,
    this.photoUrl,
    this.medicalConditions,
    this.emergencyContacts,
    this.settings,
    this.doctorInfo,
    this.updatedAt,
  });

  // Convenience getter for id (returns uid)
  String get id => uid;

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'role': role,
      'isApproved': isApproved,
      'age': age,
      'gender': gender,
      'bloodGroup': bloodGroup,
      'photoUrl': photoUrl,
      'medicalConditions': medicalConditions,
      'emergencyContacts':
      emergencyContacts?.map((e) => e.toMap()).toList(),
      'settings': settings?.toMap(),
      'doctorInfo': doctorInfo?.toMap(),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  // Create from Firestore document
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      role: map['role'] ?? 'patient',
      isApproved: map['isApproved'] ?? false,
      age: map['age'],
      gender: map['gender'],
      bloodGroup: map['bloodGroup'],
      photoUrl: map['photoUrl'],
      medicalConditions: map['medicalConditions'] != null
          ? List<String>.from(map['medicalConditions'])
          : null,
      emergencyContacts: map['emergencyContacts'] != null
          ? (map['emergencyContacts'] as List)
          .map((e) => EmergencyContact.fromMap(e))
          .toList()
          : null,
      settings: map['settings'] != null
          ? UserSettings.fromMap(map['settings'])
          : null,
      doctorInfo: map['doctorInfo'] != null
          ? DoctorInfo.fromMap(map['doctorInfo'])
          : null,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  // Copy with method
  UserModel copyWith({
    String? uid,
    String? email,
    String? name,
    String? role,
    bool? isApproved,
    int? age,
    String? gender,
    String? bloodGroup,
    String? photoUrl,
    List<String>? medicalConditions,
    List<EmergencyContact>? emergencyContacts,
    UserSettings? settings,
    DoctorInfo? doctorInfo,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      isApproved: isApproved ?? this.isApproved,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      photoUrl: photoUrl ?? this.photoUrl,
      medicalConditions: medicalConditions ?? this.medicalConditions,
      emergencyContacts: emergencyContacts ?? this.emergencyContacts,
      settings: settings ?? this.settings,
      doctorInfo: doctorInfo ?? this.doctorInfo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

// Emergency Contact Model
class EmergencyContact {
  final String name;
  final String phone;
  final String relation;
  final String? email;
  final int priority; // 1 = highest priority

  EmergencyContact({
    required this.name,
    required this.phone,
    required this.relation,
    this.email,
    required this.priority,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'relation': relation,
      'email': email,
      'priority': priority,
    };
  }

  factory EmergencyContact.fromMap(Map<String, dynamic> map) {
    return EmergencyContact(
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      relation: map['relation'] ?? '',
      email: map['email'],
      priority: map['priority'] ?? 1,
    );
  }
}

// User Settings Model
class UserSettings {
  final bool notificationsEnabled;
  final bool medicineReminders;
  final bool healthAlerts;
  final bool locationSharing;
  final String measurementUnit; // 'metric' or 'imperial'
  final bool darkMode;
  final String language;

  UserSettings({
    this.notificationsEnabled = true,
    this.medicineReminders = true,
    this.healthAlerts = true,
    this.locationSharing = false,
    this.measurementUnit = 'metric',
    this.darkMode = false,
    this.language = 'en',
  });

  Map<String, dynamic> toMap() {
    return {
      'notificationsEnabled': notificationsEnabled,
      'medicineReminders': medicineReminders,
      'healthAlerts': healthAlerts,
      'locationSharing': locationSharing,
      'measurementUnit': measurementUnit,
      'darkMode': darkMode,
      'language': language,
    };
  }

  factory UserSettings.fromMap(Map<String, dynamic> map) {
    return UserSettings(
      notificationsEnabled: map['notificationsEnabled'] ?? true,
      medicineReminders: map['medicineReminders'] ?? true,
      healthAlerts: map['healthAlerts'] ?? true,
      locationSharing: map['locationSharing'] ?? false,
      measurementUnit: map['measurementUnit'] ?? 'metric',
      darkMode: map['darkMode'] ?? false,
      language: map['language'] ?? 'en',
    );
  }

  UserSettings copyWith({
    bool? notificationsEnabled,
    bool? medicineReminders,
    bool? healthAlerts,
    bool? locationSharing,
    String? measurementUnit,
    bool? darkMode,
    String? language,
  }) {
    return UserSettings(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      medicineReminders: medicineReminders ?? this.medicineReminders,
      healthAlerts: healthAlerts ?? this.healthAlerts,
      locationSharing: locationSharing ?? this.locationSharing,
      measurementUnit: measurementUnit ?? this.measurementUnit,
      darkMode: darkMode ?? this.darkMode,
      language: language ?? this.language,
    );
  }
}

// Doctor Info Model
class DoctorInfo {
  final String specialization;
  final String? licenseNumber;
  final String? clinicName;
  final String? clinicAddress;
  final String? phone;
  final bool isVerified;
  final DateTime? verifiedAt;

  DoctorInfo({
    required this.specialization,
    this.licenseNumber,
    this.clinicName,
    this.clinicAddress,
    this.phone,
    this.isVerified = false,
    this.verifiedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'specialization': specialization,
      'licenseNumber': licenseNumber,
      'clinicName': clinicName,
      'clinicAddress': clinicAddress,
      'phone': phone,
      'isVerified': isVerified,
      'verifiedAt': verifiedAt != null ? Timestamp.fromDate(verifiedAt!) : null,
    };
  }

  factory DoctorInfo.fromMap(Map<String, dynamic> map) {
    return DoctorInfo(
      specialization: map['specialization'] ?? '',
      licenseNumber: map['licenseNumber'],
      clinicName: map['clinicName'],
      clinicAddress: map['clinicAddress'],
      phone: map['phone'],
      isVerified: map['isVerified'] ?? false,
      verifiedAt: map['verifiedAt'] != null
          ? (map['verifiedAt'] as Timestamp).toDate()
          : null,
    );
  }
}

// Doctor Request Model (for admin approval)
class DoctorRequest {
  final String requestId;
  final String userId;
  final String email;
  final String name;
  final String specialization;
  final String? licenseNumber;
  final String? clinicName;
  final String? clinicAddress;
  final String? phone;
  final String status; // 'pending', 'approved', 'rejected'
  final DateTime requestedAt;
  final DateTime? reviewedAt;
  final String? reviewedBy; // admin userId
  final String? rejectionReason;

  DoctorRequest({
    required this.requestId,
    required this.userId,
    required this.email,
    required this.name,
    required this.specialization,
    this.licenseNumber,
    this.clinicName,
    this.clinicAddress,
    this.phone,
    this.status = 'pending',
    required this.requestedAt,
    this.reviewedAt,
    this.reviewedBy,
    this.rejectionReason,
  });

  Map<String, dynamic> toMap() {
    return {
      'requestId': requestId,
      'userId': userId,
      'email': email,
      'name': name,
      'specialization': specialization,
      'licenseNumber': licenseNumber,
      'clinicName': clinicName,
      'clinicAddress': clinicAddress,
      'phone': phone,
      'status': status,
      'requestedAt': Timestamp.fromDate(requestedAt),
      'reviewedAt': reviewedAt != null ? Timestamp.fromDate(reviewedAt!) : null,
      'reviewedBy': reviewedBy,
      'rejectionReason': rejectionReason,
    };
  }

  factory DoctorRequest.fromMap(Map<String, dynamic> map) {
    return DoctorRequest(
      requestId: map['requestId'] ?? '',
      userId: map['userId'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      specialization: map['specialization'] ?? '',
      licenseNumber: map['licenseNumber'],
      clinicName: map['clinicName'],
      clinicAddress: map['clinicAddress'],
      phone: map['phone'],
      status: map['status'] ?? 'pending',
      requestedAt: (map['requestedAt'] as Timestamp).toDate(),
      reviewedAt: map['reviewedAt'] != null
          ? (map['reviewedAt'] as Timestamp).toDate()
          : null,
      reviewedBy: map['reviewedBy'],
      rejectionReason: map['rejectionReason'],
    );
  }
}
