import 'package:cloud_firestore/cloud_firestore.dart';

class LocationData {
  final double latitude;
  final double longitude;
  final double? accuracy;
  final DateTime timestamp;

  LocationData({
    required this.latitude,
    required this.longitude,
    this.accuracy,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'accuracy': accuracy,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  factory LocationData.fromMap(Map<String, dynamic> map) {
    return LocationData(
      latitude: map['latitude']?.toDouble() ?? 0.0,
      longitude: map['longitude']?.toDouble() ?? 0.0,
      accuracy: map['accuracy']?.toDouble(),
      timestamp: (map['timestamp'] as Timestamp).toDate(),
    );
  }

  String get googleMapsLink {
    return 'https://www.google.com/maps?q=$latitude,$longitude';
  }

  String get coordinates {
    return '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';
  }
}

class SOSAlert {
  final String id;
  final String userId;
  final String userName;
  final LocationData location;
  final DateTime triggeredAt;
  final List<String> sentTo; // List of contact phone numbers/emails
  final bool cancelled;
  final DateTime? cancelledAt;
  final String? reason;

  SOSAlert({
    required this.id,
    required this.userId,
    required this.userName,
    required this.location,
    required this.triggeredAt,
    required this.sentTo,
    this.cancelled = false,
    this.cancelledAt,
    this.reason,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'location': location.toMap(),
      'triggeredAt': Timestamp.fromDate(triggeredAt),
      'sentTo': sentTo,
      'cancelled': cancelled,
      'cancelledAt': cancelledAt != null
          ? Timestamp.fromDate(cancelledAt!)
          : null,
      'reason': reason,
    };
  }

  factory SOSAlert.fromMap(Map<String, dynamic> map, String documentId) {
    return SOSAlert(
      id: documentId,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      location: LocationData.fromMap(map['location']),
      triggeredAt: (map['triggeredAt'] as Timestamp).toDate(),
      sentTo: List<String>.from(map['sentTo'] ?? []),
      cancelled: map['cancelled'] ?? false,
      cancelledAt: map['cancelledAt'] != null
          ? (map['cancelledAt'] as Timestamp).toDate()
          : null,
      reason: map['reason'],
    );
  }

  String getSMSMessage() {
    return '🚨 EMERGENCY ALERT! 🚨\n\n'
        '$userName needs help!\n\n'
        'Location: ${location.coordinates}\n'
        'Google Maps: ${location.googleMapsLink}\n\n'
        'Time: ${triggeredAt.toString()}\n\n'
        'Please check on them immediately!';
  }
}

class Pharmacy {
  final String id;
  final String name;
  final String address;
  final LocationData location;
  final String? phone;
  final double? rating;
  final bool isOpen;

  Pharmacy({
    required this.id,
    required this.name,
    required this.address,
    required this.location,
    this.phone,
    this.rating,
    this.isOpen = true,
  });

  // Calculate distance from user location (in km)
  double distanceFrom(double userLat, double userLng) {
    const double earthRadius = 6371; // km
    final dLat = _toRadians(location.latitude - userLat);
    final dLng = _toRadians(location.longitude - userLng);

    final a = (dLat / 2).abs() * (dLat / 2).abs() +
        userLat.abs() *
            location.latitude.abs() *
            (dLng / 2).abs() *
            (dLng / 2).abs();
    final c = 2 * (a.abs());

    return earthRadius * c;
  }

  double _toRadians(double degree) {
    return degree * (3.14159265359 / 180);
  }

  String getDistanceText(double userLat, double userLng) {
    final distance = distanceFrom(userLat, userLng);
    if (distance < 1) {
      return '${(distance * 1000).round()} m away';
    } else {
      return '${distance.toStringAsFixed(1)} km away';
    }
  }
}
