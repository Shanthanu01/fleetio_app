import 'package:geolocator/geolocator.dart';
import 'package:flutter/material.dart';

class LocationService {
  // ✅ Request location permissions
  static Future<bool> requestPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.deniedForever) {
        return false; // User denied forever
      }
    }
    return permission == LocationPermission.whileInUse || permission == LocationPermission.always;
  }

  // ✅ Get current location of driver
  static Future<Position?> getCurrentLocation() async {
    bool hasPermission = await requestPermission();
    if (!hasPermission) return null;

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  // ✅ Check if user is within Chennai boundary
  static bool isWithinChennai(Position position) {
    double lat = position.latitude;
    double lon = position.longitude;

    // Approximate boundary of Chennai (You can refine this)
    double minLat = 12.80;
    double maxLat = 13.20;
    double minLon = 79.90;
    double maxLon = 80.30;

    return lat >= minLat && lat <= maxLat && lon >= minLon && lon <= maxLon;
  }
}
