import 'package:geolocator/geolocator.dart';

import '../models/place.dart';
import 'place_service.dart';

class LocationResult {
  final Place? place;
  final String? error;
  final bool canOpenSettings;
  const LocationResult({this.place, this.error, this.canOpenSettings = false});
}

class LocationService {
  /// Meminta izin lalu mengambil lokasi perkiraan (akurasi rendah sudah cukup
  /// untuk data kualitas udara dan lebih hemat baterai).
  static Future<LocationResult> current() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        return const LocationResult(
          error: 'Lokasi di HP kamu sedang mati. Nyalakan dulu, atau cari nama kota di bawah.',
        );
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied) {
        return const LocationResult(
          error: 'Izin lokasi belum diberikan. Kamu tetap bisa cari kota secara manual.',
        );
      }
      if (perm == LocationPermission.deniedForever) {
        return const LocationResult(
          error: 'Izin lokasi diblokir. Buka pengaturan untuk mengizinkan, atau cari kota secara manual.',
          canOpenSettings: true,
        );
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 15),
        ),
      );
      final place = await PlaceService.fromCoordinates(
        pos.latitude,
        pos.longitude,
      );
      return LocationResult(place: place);
    } catch (_) {
      return const LocationResult(
        error: 'Belum berhasil mendapatkan lokasi. Coba lagi, atau cari nama kota di bawah.',
      );
    }
  }

  static Future<void> openSettings() => Geolocator.openAppSettings();
}
