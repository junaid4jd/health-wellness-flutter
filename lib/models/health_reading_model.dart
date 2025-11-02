import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:health_wellness/core/constants/app_constants.dart';

class HealthReading {
  final String id;
  final String userId;
  final String type; // 'bp' or 'sugar'
  final DateTime timestamp;

  // Blood Pressure fields
  final int? systolic;
  final int? diastolic;
  final int? pulse;

  // Blood Sugar fields
  final int? glucose;
  final String? sugarType; // 'Fasting', 'Post-Prandial', 'Random'

  final String? context; // 'Morning', 'After Meal', etc.
  final String? note;
  final bool isAbnormal;
  final String? severity; // 'normal', 'caution', 'danger'

  HealthReading({
    required this.id,
    required this.userId,
    required this.type,
    required this.timestamp,
    this.systolic,
    this.diastolic,
    this.pulse,
    this.glucose,
    this.sugarType,
    this.context,
    this.note,
    required this.isAbnormal,
    this.severity,
  });

  // Calculate BP severity
  static String calculateBPSeverity(int systolic, int diastolic) {
    if (systolic >= AppConstants.bpSystolicVeryHighMin ||
        diastolic >= AppConstants.bpDiastolicVeryHighMin ||
        systolic <= AppConstants.bpSystolicLowMax ||
        diastolic <= AppConstants.bpDiastolicLowMax) {
      return 'danger';
    } else if (systolic >= AppConstants.bpSystolicHighMin ||
        diastolic >= AppConstants.bpDiastolicHighMin) {
      return 'caution';
    }
    return 'normal';
  }

  // Calculate Sugar severity
  static String calculateSugarSeverity(int glucose) {
    if (glucose >= AppConstants.sugarCriticalMin ||
        glucose <= AppConstants.sugarHypoglycemiaMax) {
      return 'danger';
    } else if (glucose >= AppConstants.sugarHighMin) {
      return 'caution';
    }
    return 'normal';
  }

  // Check if BP reading is abnormal
  static bool isBPAbnormal(int systolic, int diastolic) {
    return calculateBPSeverity(systolic, diastolic) != 'normal';
  }

  // Check if Sugar reading is abnormal
  static bool isSugarAbnormal(int glucose) {
    return calculateSugarSeverity(glucose) != 'normal';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'type': type,
      'timestamp': Timestamp.fromDate(timestamp),
      'systolic': systolic,
      'diastolic': diastolic,
      'pulse': pulse,
      'glucose': glucose,
      'sugarType': sugarType,
      'context': context,
      'note': note,
      'isAbnormal': isAbnormal,
      'severity': severity,
    };
  }

  factory HealthReading.fromMap(Map<String, dynamic> map, String documentId) {
    return HealthReading(
      id: documentId,
      userId: map['userId'] ?? '',
      type: map['type'] ?? '',
      timestamp: (map['timestamp'] as Timestamp).toDate(),
      systolic: map['systolic'],
      diastolic: map['diastolic'],
      pulse: map['pulse'],
      glucose: map['glucose'],
      sugarType: map['sugarType'],
      context: map['context'],
      note: map['note'],
      isAbnormal: map['isAbnormal'] ?? false,
      severity: map['severity'],
    );
  }

  // Create BP reading
  factory HealthReading.bloodPressure({
    required String id,
    required String userId,
    required DateTime timestamp,
    required int systolic,
    required int diastolic,
    int? pulse,
    String? context,
    String? note,
  }) {
    final severity = calculateBPSeverity(systolic, diastolic);
    return HealthReading(
      id: id,
      userId: userId,
      type: 'bp',
      timestamp: timestamp,
      systolic: systolic,
      diastolic: diastolic,
      pulse: pulse,
      context: context,
      note: note,
      isAbnormal: severity != 'normal',
      severity: severity,
    );
  }

  // Create Sugar reading
  factory HealthReading.bloodSugar({
    required String id,
    required String userId,
    required DateTime timestamp,
    required int glucose,
    required String sugarType,
    String? context,
    String? note,
  }) {
    final severity = calculateSugarSeverity(glucose);
    return HealthReading(
      id: id,
      userId: userId,
      type: 'sugar',
      timestamp: timestamp,
      glucose: glucose,
      sugarType: sugarType,
      context: context,
      note: note,
      isAbnormal: severity != 'normal',
      severity: severity,
    );
  }

  // Get formatted display text
  String getDisplayText() {
    if (type == 'bp') {
      return '$systolic/$diastolic mmHg${pulse != null ? ' • $pulse bpm' : ''}';
    } else {
      return '$glucose mg/dL • $sugarType';
    }
  }

  // Get alert message for abnormal readings
  String? getAlertMessage() {
    if (!isAbnormal) return null;

    if (type == 'bp') {
      if (severity == 'danger') {
        if (systolic! <= AppConstants.bpSystolicLowMax ||
            diastolic! <= AppConstants.bpDiastolicLowMax) {
          return '⚠️ ALERT: Your blood pressure is dangerously LOW. Please rest and contact your doctor immediately.';
        } else {
          return '🚨 CRITICAL: Your blood pressure is very HIGH! Please rest and seek immediate medical attention.';
        }
      } else if (severity == 'caution') {
        return '⚠️ CAUTION: Your blood pressure is elevated. Monitor closely and consult your doctor.';
      }
    } else if (type == 'sugar') {
      if (severity == 'danger') {
        if (glucose! <= AppConstants.sugarHypoglycemiaMax) {
          return '🚨 CRITICAL: Your blood sugar is dangerously LOW (Hypoglycemia). Consume sugar immediately and contact your doctor.';
        } else {
          return '🚨 CRITICAL: Your blood sugar is critically HIGH! Contact your doctor immediately.';
        }
      } else if (severity == 'caution') {
        return '⚠️ CAUTION: Your blood sugar is elevated. Monitor your diet and medication.';
      }
    }

    return null;
  }
}
