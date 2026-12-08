import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/place.dart';

/// Data udara luar ruangan (PM2.5 saat ini dan prakiraan per jam).
class OutdoorAir {
  final double pm25;
  final double pm10;
  final int? usAqi;

  /// PM2.5 per jam, mulai dari jam sekarang (maks. 24 nilai).
  final List<double> hourlyPm25;

  /// Jam dalam sehari (0-23) untuk indeks pertama [hourlyPm25].
  final int startHour;
  final DateTime? updatedAt;

  /// True jika memakai data contoh karena gagal mengambil data asli.
  final bool isFallback;

  const OutdoorAir({
    required this.pm25,
    required this.pm10,
    required this.usAqi,
    required this.hourlyPm25,
    required this.startHour,
    required this.updatedAt,
    required this.isFallback,
  });

  factory OutdoorAir.fallback() {
    final now = DateTime.now();
    // Pola contoh: lebih tinggi pagi dan sore (jam sibuk).
    final hours = List<double>.generate(24, (i) {
      final h = (now.hour + i) % 24;
      final peak = (h >= 6 && h <= 9) || (h >= 17 && h <= 20);
      return peak ? 48.0 : 26.0;
    });
    return OutdoorAir(
      pm25: hours.first,
      pm10: 45,
      usAqi: null,
      hourlyPm25: hours,
      startHour: now.hour,
      updatedAt: null,
      isFallback: true,
    );
  }
}

class OutdoorAirService {
  /// Mengambil data dari Open-Meteo Air Quality API (tanpa API key).
  static Future<OutdoorAir> fetch(Place place) async {
    try {
      final uri = Uri.parse(
        'https://air-quality-api.open-meteo.com/v1/air-quality'
        '?latitude=${place.lat}&longitude=${place.lon}'
        '&current=pm2_5,pm10,us_aqi&hourly=pm2_5'
        '&forecast_days=2&timezone=auto',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return OutdoorAir.fallback();

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final current = data['current'] as Map<String, dynamic>;
      final pm25 = (current['pm2_5'] as num?)?.toDouble();
      if (pm25 == null) return OutdoorAir.fallback();
      final pm10 = (current['pm10'] as num?)?.toDouble() ?? pm25;
      final aqi = (current['us_aqi'] as num?)?.toInt();
      final nowTime = DateTime.parse(current['time'] as String);
      final nowHour = DateTime(
        nowTime.year,
        nowTime.month,
        nowTime.day,
        nowTime.hour,
      );

      final hourly = data['hourly'] as Map<String, dynamic>;
      final times = (hourly['time'] as List).map((e) => e as String).toList();
      final values = (hourly['pm2_5'] as List)
          .map((e) => (e as num?)?.toDouble() ?? pm25)
          .toList();

      int idx = times.indexWhere((t) => !DateTime.parse(t).isBefore(nowHour));
      if (idx < 0) idx = 0;
      final slice = values.skip(idx).take(24).toList();
      if (slice.isEmpty) return OutdoorAir.fallback();

      return OutdoorAir(
        pm25: pm25,
        pm10: pm10,
        usAqi: aqi,
        hourlyPm25: slice,
        startHour: nowHour.hour,
        updatedAt: DateTime.now(),
        isFallback: false,
      );
    } catch (_) {
      return OutdoorAir.fallback();
    }
  }
}
