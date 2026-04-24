import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/safe_zone.dart';

class GeofenceService {
  static const String _safeZonesKey = 'safe_zones_v1';

  Future<List<SafeZone>> loadSafeZones() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_safeZonesKey);
    if (raw == null || raw.isEmpty) {
      return <SafeZone>[];
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => SafeZone.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveSafeZones(List<SafeZone> zones) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(zones.map((z) => z.toMap()).toList());
    await prefs.setString(_safeZonesKey, payload);
  }

  Future<Position?> getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return null;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.best),
    );
  }

  bool isOutsideSafeZones(Position position, List<SafeZone> zones) {
    if (zones.isEmpty) {
      return false;
    }

    for (final zone in zones) {
      final distance = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        zone.latitude,
        zone.longitude,
      );
      if (distance <= zone.radiusMeters) {
        return false;
      }
    }

    return true;
  }
}
