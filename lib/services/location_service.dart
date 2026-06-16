import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationService {
  static Future<Position?> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }

    if (permission == LocationPermission.deniedForever) return null;

    try {
      return await Geolocator.getCurrentPosition(
        // ignore: deprecated_member_use
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      print("Location Error: $e");
      return null;
    }
  }

  static Future<String?> getAddressFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      );

      if (placemarks.isEmpty) return null;

      final place = placemarks.first;

      final parts = [
        place.thoroughfare, // Jalan Budi Utomo
        place.subLocality, // Ronowijayan
        place.locality, // Kecamatan Siman
        place.subAdministrativeArea, // Kabupaten Ponorogo
        place.administrativeArea, // Jawa Timur
      ].where((p) => p != null && p.isNotEmpty).toList();

      return parts.join(', ');
    } catch (e) {
      print("Geocoding Error: $e");
      return null;
    }
  }
}
