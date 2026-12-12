import 'package:geolocator/geolocator.dart';


class LocationService {
  // Contoh koordinat titik pusat Kampus (Banten / Tangerang)
  static const double campusLatitude = -6.2567;
  static const double campusLongitude = 106.6185;
  static const double allowedRadiusMeters = 500.0; // Radius toleransi 500 meter


  /// Mengambil posisi GPS perangkat saat ini dengan validasi izin
  static Future<Position> getCurrentPosition() async {
    // 1. Cek apakah layanan GPS (Location Service) aktif di perangkat
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Layanan GPS tidak aktif. Silakan nyalakan GPS perangkat.');
    }


    // 2. Cek dan minta izin akses lokasi ke pengguna
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Izin akses lokasi ditolak oleh pengguna.');
      }
    }


    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Izin lokasi ditolak permanen. Aktifkan melalui Pengaturan Aplikasi.',
      );
    }


    // 3. Ambil koordinat dengan akurasi tinggi
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }


  /// Menghitung jarak (dalam meter) dari posisi pengguna ke titik pusat kampus
  static double calculateDistanceToCampus(double userLat, double userLng) {
    return Geolocator.distanceBetween(
      userLat,
      userLng,
      campusLatitude,
      campusLongitude,
    );
  }


  /// Mengecek apakah pengguna berada di dalam area radius kampus
  static bool isWithinCampusArea(double userLat, double userLng) {
    final distance = calculateDistanceToCampus(userLat, userLng);
    return distance <= allowedRadiusMeters;
  }
}