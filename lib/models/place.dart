/// Lokasi yang dipilih pengguna (murni Dart).
class Place {
  final String name;
  final String subtitle;
  final double lat;
  final double lon;

  const Place({
    required this.name,
    required this.subtitle,
    required this.lat,
    required this.lon,
  });

  bool sameAs(Place o) =>
      (lat - o.lat).abs() < 0.01 && (lon - o.lon).abs() < 0.01;

  Map<String, dynamic> toJson() => {
    'name': name,
    'subtitle': subtitle,
    'lat': lat,
    'lon': lon,
  };

  factory Place.fromJson(Map<String, dynamic> j) => Place(
    name: j['name'] as String,
    subtitle: (j['subtitle'] as String?) ?? '',
    lat: (j['lat'] as num).toDouble(),
    lon: (j['lon'] as num).toDouble(),
  );
}
