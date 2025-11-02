import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:health_wellness/models/location_model.dart';
import 'package:health_wellness/core/services/firestore_service.dart';
import 'package:url_launcher/url_launcher.dart';

class LocationService {
  static final LocationService _instance = LocationService._internal();

  factory LocationService() => _instance;

  LocationService._internal();

  final FirestoreService _firestoreService = FirestoreService();

  // Check if location services are enabled
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  // Check location permission status
  Future<LocationPermission> checkPermission() async {
    return await Geolocator.checkPermission();
  }

  // Request location permission
  Future<LocationPermission> requestPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return permission;
  }

  // Request background location permission (Android 10+)
  Future<PermissionStatus> requestBackgroundPermission() async {
    return await Permission.locationAlways.request();
  }

  // Get current location
  Future<LocationData?> getCurrentLocation() async {
    try {
      // Check if service is enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled');
      }

      // Check permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permission denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception(
            'Location permissions are permanently denied. Please enable them in settings.');
      }

      // Get position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      return LocationData(
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
        timestamp: position.timestamp ?? DateTime.now(),
      );
    } catch (e) {
      print('Error getting location: $e');
      return null;
    }
  }

  // Get location stream for real-time tracking
  Stream<LocationData> getLocationStream() {
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10, // Update every 10 meters
    );

    return Geolocator.getPositionStream(locationSettings: locationSettings)
        .map((position) =>
        LocationData(
          latitude: position.latitude,
          longitude: position.longitude,
          accuracy: position.accuracy,
          timestamp: position.timestamp ?? DateTime.now(),
        ));
  }

  // Update user location in Firestore
  Future<void> updateUserLocation(String userId) async {
    try {
      final location = await getCurrentLocation();
      if (location != null) {
        await _firestoreService.updateUserLocation(userId, location);
      }
    } catch (e) {
      print('Error updating user location: $e');
      rethrow;
    }
  }

  // Calculate distance between two points (in kilometers)
  double calculateDistance(double lat1,
      double lon1,
      double lat2,
      double lon2,) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2) / 1000;
  }

  // Open location in maps
  Future<void> openInMaps(double latitude, double longitude) async {
    final url = 'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
    final uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw Exception('Could not open maps');
    }
  }

  // Get address from coordinates (reverse geocoding)
  // Note: Requires additional package like geocoding
  // Future<String> getAddressFromCoordinates(
  //   double latitude,
  //   double longitude,
  // ) async {
  //   try {
  //     List<Placemark> placemarks = await placemarkFromCoordinates(
  //       latitude,
  //       longitude,
  //     );
  //
  //     if (placemarks.isNotEmpty) {
  //       final place = placemarks.first;
  //       return '${place.street}, ${place.locality}, ${place.country}';
  //     }
  //     return 'Unknown location';
  //   } catch (e) {
  //     return 'Unknown location';
  //   }
  // }

  // Trigger SOS alert
  Future<SOSAlert> triggerSOS({
    required String userId,
    required String userName,
    required List<String> emergencyContacts,
  }) async {
    try {
      // Get current location
      final location = await getCurrentLocation();

      if (location == null) {
        throw Exception('Unable to get current location');
      }

      // Create SOS alert
      final alert = SOSAlert(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,
        userName: userName,
        location: location,
        triggeredAt: DateTime.now(),
        sentTo: emergencyContacts,
        cancelled: false,
      );

      // Save to Firestore
      await _firestoreService.saveSOSAlert(alert);

      // Send SMS to emergency contacts (if available)
      // This requires additional SMS permission and functionality
      // await _sendSOSSMS(alert);

      return alert;
    } catch (e) {
      print('Error triggering SOS: $e');
      rethrow;
    }
  }

  // Send SOS SMS (requires url_launcher and SMS permission)
  Future<void> sendSOSSMS(SOSAlert alert) async {
    final message =
        '🚨 EMERGENCY ALERT from ${alert.userName}!\n\n'
        'Location: https://www.google.com/maps/search/?api=1&query=${alert.location.latitude},${alert.location.longitude}\n\n'
        'Time: ${alert.triggeredAt}\n'
        'Please check on them immediately!';

    for (final contact in alert.sentTo) {
      // Remove non-numeric characters from phone number
      final phone = contact.replaceAll(RegExp(r'[^0-9]'), '');

      final uri = Uri.parse('sms:$phone?body=${Uri.encodeComponent(message)}');

      try {
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
        }
      } catch (e) {
        print('Error sending SMS to $phone: $e');
      }
    }
  }

  // Make emergency call
  Future<void> makeEmergencyCall(String phoneNumber) async {
    final uri = Uri.parse('tel:$phoneNumber');

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw Exception('Could not make call');
    }
  }

  // Open settings (to enable location permissions)
  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  // Open app settings
  Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }

  // Get last known location
  Future<LocationData?> getLastKnownLocation() async {
    try {
      final position = await Geolocator.getLastKnownPosition();

      if (position == null) return null;

      return LocationData(
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
        timestamp: position.timestamp ?? DateTime.now(),
      );
    } catch (e) {
      print('Error getting last known location: $e');
      return null;
    }
  }

  // Check if location is within radius
  bool isWithinRadius({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
    required double radiusInKm,
  }) {
    final distance = calculateDistance(lat1, lon1, lat2, lon2);
    return distance <= radiusInKm;
  }

  // Find nearby pharmacies (placeholder - requires Places API)
  Future<List<Pharmacy>> findNearbyPharmacies({
    required double latitude,
    required double longitude,
    double radiusInKm = 5,
  }) async {
    // TODO: Implement with Google Places API
    // For now, return empty list
    return [];
  }
}
