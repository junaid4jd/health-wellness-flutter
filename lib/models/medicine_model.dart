import 'package:cloud_firestore/cloud_firestore.dart';

class Medicine {
  final String id;
  final String userId;
  final String name;
  final String dosage;
  final String frequency; // 'Once Daily', 'Twice Daily', etc.
  final List<String> times; // ['09:00', '21:00']
  final int totalQuantity;
  final int dailyConsumption;
  final DateTime startDate;
  final DateTime? endDate;
  final String? condition; // Associated medical condition
  final String? instructions; // e.g., 'Take with water', 'After meal'
  final int lowStockThreshold; // Days
  final int remainingQuantity;
  final DateTime? lastRefillDate;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Medicine({
    required this.id,
    required this.userId,
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.times,
    required this.totalQuantity,
    required this.dailyConsumption,
    required this.startDate,
    this.endDate,
    this.condition,
    this.instructions,
    this.lowStockThreshold = 3,
    required this.remainingQuantity,
    this.lastRefillDate,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
  });

  // Calculate remaining days
  int get remainingDays {
    if (remainingQuantity <= 0 || dailyConsumption <= 0) return 0;
    return (remainingQuantity / dailyConsumption).ceil();
  }

  // Check if stock is low
  bool get isLowStock {
    return remainingDays <= lowStockThreshold && remainingDays > 0;
  }

  // Check if out of stock
  bool get isOutOfStock {
    return remainingQuantity <= 0;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'times': times,
      'totalQuantity': totalQuantity,
      'dailyConsumption': dailyConsumption,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': endDate != null ? Timestamp.fromDate(endDate!) : null,
      'condition': condition,
      'instructions': instructions,
      'lowStockThreshold': lowStockThreshold,
      'remainingQuantity': remainingQuantity,
      'lastRefillDate':
      lastRefillDate != null ? Timestamp.fromDate(lastRefillDate!) : null,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  factory Medicine.fromMap(Map<String, dynamic> map, String documentId) {
    return Medicine(
      id: documentId,
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      dosage: map['dosage'] ?? '',
      frequency: map['frequency'] ?? '',
      times: List<String>.from(map['times'] ?? []),
      totalQuantity: map['totalQuantity'] ?? 0,
      dailyConsumption: map['dailyConsumption'] ?? 1,
      startDate: (map['startDate'] as Timestamp).toDate(),
      endDate: map['endDate'] != null
          ? (map['endDate'] as Timestamp).toDate()
          : null,
      condition: map['condition'],
      instructions: map['instructions'],
      lowStockThreshold: map['lowStockThreshold'] ?? 3,
      remainingQuantity: map['remainingQuantity'] ?? 0,
      lastRefillDate: map['lastRefillDate'] != null
          ? (map['lastRefillDate'] as Timestamp).toDate()
          : null,
      isActive: map['isActive'] ?? true,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Medicine copyWith({
    String? id,
    String? userId,
    String? name,
    String? dosage,
    String? frequency,
    List<String>? times,
    int? totalQuantity,
    int? dailyConsumption,
    DateTime? startDate,
    DateTime? endDate,
    String? condition,
    String? instructions,
    int? lowStockThreshold,
    int? remainingQuantity,
    DateTime? lastRefillDate,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Medicine(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      frequency: frequency ?? this.frequency,
      times: times ?? this.times,
      totalQuantity: totalQuantity ?? this.totalQuantity,
      dailyConsumption: dailyConsumption ?? this.dailyConsumption,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      condition: condition ?? this.condition,
      instructions: instructions ?? this.instructions,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      remainingQuantity: remainingQuantity ?? this.remainingQuantity,
      lastRefillDate: lastRefillDate ?? this.lastRefillDate,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

// Medicine Log Model (for tracking taken/missed doses)
class MedicineLog {
  final String id;
  final String medicineId;
  final String userId;
  final DateTime scheduledTime;
  final DateTime? takenTime;
  final String status; // 'taken', 'missed', 'skipped'
  final String? note;

  MedicineLog({
    required this.id,
    required this.medicineId,
    required this.userId,
    required this.scheduledTime,
    this.takenTime,
    required this.status,
    this.note,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medicineId': medicineId,
      'userId': userId,
      'scheduledTime': Timestamp.fromDate(scheduledTime),
      'takenTime': takenTime != null ? Timestamp.fromDate(takenTime!) : null,
      'status': status,
      'note': note,
    };
  }

  factory MedicineLog.fromMap(Map<String, dynamic> map, String documentId) {
    return MedicineLog(
      id: documentId,
      medicineId: map['medicineId'] ?? '',
      userId: map['userId'] ?? '',
      scheduledTime: (map['scheduledTime'] as Timestamp).toDate(),
      takenTime: map['takenTime'] != null
          ? (map['takenTime'] as Timestamp).toDate()
          : null,
      status: map['status'] ?? 'missed',
      note: map['note'],
    );
  }
}
