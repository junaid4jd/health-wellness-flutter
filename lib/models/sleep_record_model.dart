import 'package:cloud_firestore/cloud_firestore.dart';

class SleepRecord {
  final String id;
  final String userId;
  final DateTime date; // Date of sleep (bedtime date)
  final DateTime bedtime;
  final DateTime wakeupTime;
  final int quality; // 1-5 rating
  final List<String>? factors; // Sleep disturbances, environment, etc.
  final String? note;
  final DateTime createdAt;

  SleepRecord({
    required this.id,
    required this.userId,
    required this.date,
    required this.bedtime,
    required this.wakeupTime,
    required this.quality,
    this.factors,
    this.note,
    required this.createdAt,
  });

  // Get duration as Duration object
  Duration get duration {
    return wakeupTime.difference(bedtime);
  }

  // Calculate duration in hours
  double get durationInHours {
    final duration = wakeupTime.difference(bedtime);
    return duration.inMinutes / 60.0;
  }

  // Get duration as formatted string (e.g., "7h 30m")
  String get durationFormatted {
    final duration = wakeupTime.difference(bedtime);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return '${hours}h ${minutes}m';
  }

  // Get quality label
  String get qualityLabel {
    switch (quality) {
      case 1:
        return 'Very Poor';
      case 2:
        return 'Poor';
      case 3:
        return 'Fair';
      case 4:
        return 'Good';
      case 5:
        return 'Excellent';
      default:
        return 'Unknown';
    }
  }

  // Check if sleep duration is adequate (7-9 hours)
  bool get isAdequate {
    final hours = durationInHours;
    return hours >= 7 && hours <= 9;
  }

  // Check if insufficient sleep (< 6 hours)
  bool get isInsufficient {
    return durationInHours < 6;
  }

  // Check if excessive sleep (> 10 hours)
  bool get isExcessive {
    return durationInHours > 10;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'date': Timestamp.fromDate(date),
      'bedtime': Timestamp.fromDate(bedtime),
      'wakeupTime': Timestamp.fromDate(wakeupTime),
      'quality': quality,
      'factors': factors,
      'note': note,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory SleepRecord.fromMap(Map<String, dynamic> map, String documentId) {
    return SleepRecord(
      id: documentId,
      userId: map['userId'] ?? '',
      date: (map['date'] as Timestamp).toDate(),
      bedtime: (map['bedtime'] as Timestamp).toDate(),
      wakeupTime: (map['wakeupTime'] as Timestamp).toDate(),
      quality: map['quality'] ?? 3,
      factors: map['factors'] != null
          ? List<String>.from(map['factors'])
          : null,
      note: map['note'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  SleepRecord copyWith({
    String? id,
    String? userId,
    DateTime? date,
    DateTime? bedtime,
    DateTime? wakeupTime,
    int? quality,
    List<String>? factors,
    String? note,
    DateTime? createdAt,
  }) {
    return SleepRecord(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      bedtime: bedtime ?? this.bedtime,
      wakeupTime: wakeupTime ?? this.wakeupTime,
      quality: quality ?? this.quality,
      factors: factors ?? this.factors,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

// Sleep Statistics Model
class SleepStatistics {
  final double averageDuration;
  final double averageQuality;
  final DateTime? averageBedtime;
  final DateTime? averageWakeupTime;
  final int totalRecords;
  final int adequateSleepDays;
  final int insufficientSleepDays;
  final double consistencyScore; // 0-100

  SleepStatistics({
    required this.averageDuration,
    required this.averageQuality,
    this.averageBedtime,
    this.averageWakeupTime,
    required this.totalRecords,
    required this.adequateSleepDays,
    required this.insufficientSleepDays,
    required this.consistencyScore,
  });

  // Calculate from list of sleep records
  factory SleepStatistics.fromRecords(List<SleepRecord> records) {
    if (records.isEmpty) {
      return SleepStatistics(
        averageDuration: 0,
        averageQuality: 0,
        totalRecords: 0,
        adequateSleepDays: 0,
        insufficientSleepDays: 0,
        consistencyScore: 0,
      );
    }

    // Calculate averages
    double totalDuration = 0;
    double totalQuality = 0;
    int adequateDays = 0;
    int insufficientDays = 0;
    List<int> bedtimeMinutes = [];
    List<int> wakeupMinutes = [];

    for (var record in records) {
      totalDuration += record.durationInHours;
      totalQuality += record.quality;

      if (record.isAdequate) adequateDays++;
      if (record.isInsufficient) insufficientDays++;

      // Store time in minutes from midnight for averaging
      bedtimeMinutes.add(record.bedtime.hour * 60 + record.bedtime.minute);
      wakeupMinutes.add(record.wakeupTime.hour * 60 + record.wakeupTime.minute);
    }

    final avgDuration = totalDuration / records.length;
    final avgQuality = totalQuality / records.length;

    // Calculate average bedtime and wakeup time
    final avgBedtimeMin = bedtimeMinutes.reduce((a, b) => a + b) ~/
        records.length;
    final avgWakeupMin = wakeupMinutes.reduce((a, b) => a + b) ~/
        records.length;

    final now = DateTime.now();
    final avgBedtime = DateTime(
      now.year,
      now.month,
      now.day,
      avgBedtimeMin ~/ 60,
      avgBedtimeMin % 60,
    );
    final avgWakeup = DateTime(
      now.year,
      now.month,
      now.day,
      avgWakeupMin ~/ 60,
      avgWakeupMin % 60,
    );

    // Calculate consistency score (based on standard deviation of bedtimes)
    double consistencyScore = 100;
    if (records.length > 1) {
      final variance = bedtimeMinutes
          .map((time) => (time - avgBedtimeMin) * (time - avgBedtimeMin))
          .reduce((a, b) => a + b) /
          records.length;
      final stdDev = variance;
      // Lower deviation = higher consistency (max 60 min deviation = 0 score)
      consistencyScore = ((60 - stdDev.clamp(0, 60)) / 60 * 100).clamp(0, 100);
    }

    return SleepStatistics(
      averageDuration: avgDuration,
      averageQuality: avgQuality,
      averageBedtime: avgBedtime,
      averageWakeupTime: avgWakeup,
      totalRecords: records.length,
      adequateSleepDays: adequateDays,
      insufficientSleepDays: insufficientDays,
      consistencyScore: consistencyScore,
    );
  }

  String get averageDurationFormatted {
    final hours = averageDuration.floor();
    final minutes = ((averageDuration - hours) * 60).round();
    return '${hours}h ${minutes}m';
  }
}
