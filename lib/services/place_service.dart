import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/place.dart';

/// Pencarian nama tempat (Open-Meteo Geocoding, tanpa API key) dan
/// pengubah koordinat GPS menjadi nama tempat.
class PlaceService {
  /// Mengembalikan daftar kosong jika tidak ada hasil.
  /// Melempar exception jika gagal terhubung.
  static Future<List<Place>> search(String query) async {
    final q = query.trim();
    if (q.length < 2) return [];
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': q,
      'count': '8',
      'language': 'id',
      'format': 'json',
    });
    final res = await http.get(uri).timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final results = data['results'] as List?;
    if (results == null) return [];
    return results.map((e) {
      final m = e as Map<String, dynamic>;
      final parts = <String>[
        for (final k in ['admin2', 'admin1', 'country'])
          if (m[k] is String && (m[k] as String).isNotEmpty) m[k] as String,
      ];
      return Place(
        name: m['name'] as String,
        subtitle: parts.join(', '),
        lat: (m['latitude'] as num).toDouble(),
        lon: (m['longitude'] as num).toDouble(),
      );
    }).toList();
  }

  /// Nama tempat dari koordinat. Jika gagal, tetap mengembalikan "Lokasi saya".
  static Future<Place> fromCoordinates(double lat, double lon) async {
    try {
      final uri = Uri.https(
        'api.bigdatacloud.net',
        '/data/reverse-geocode-client',
        {
          'latitude': lat.toString(),
          'longitude': lon.toString(),
          'localityLanguage': 'id',
        },
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final m = jsonDecode(res.body) as Map<String, dynamic>;
        String s(String k) => (m[k] as String?)?.trim() ?? '';
        final locality = s('locality');
        final city = s('city');
        final region = s('principalSubdivision');
        final name = locality.isNotEmpty ? locality : city;
        if (name.isNotEmpty) {
          final sub = <String>[
            if (city.isNotEmpty && city != name) city,
            if (region.isNotEmpty) region,
          ];
          return Place(
            name: name,
            subtitle: sub.join(', '),
            lat: lat,
            lon: lon,
          );
        }
      }
    } catch (_) {
      // jatuh ke nama bawaan
    }
    return Place(
      name: 'Lokasi saya',
      subtitle: '${lat.toStringAsFixed(2)}, ${lon.toStringAsFixed(2)}',
      lat: lat,
      lon: lon,
    );
  }
}
