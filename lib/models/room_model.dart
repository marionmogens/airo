/// Model data murni Dart (tanpa dependensi Flutter) agar mudah diuji.

class RoomModel {
  final String id;
  String name;

  /// 'kamar', 'kelas', 'kantor', 'keluarga', 'dapur', 'lainnya'
  String preset;
  double areaM2;
  double heightM;
  int maxCapacity;

  /// Sumber udara segar utama: 'Jendela', 'Exhaust Fan', atau 'Pintu'.
  String ventilationType;
  bool hasPurifier;

  int currentPeople;

  /// Menit sejak CO2 ruangan terakhir berada di [co2StartPpm].
  int durationMinutes;
  double co2StartPpm;
  bool ventilationOn;
  bool purifierOn;

  RoomModel({
    required this.id,
    required this.name,
    this.preset = 'lainnya',
    required this.areaM2,
    this.heightM = 3.0,
    required this.maxCapacity,
    this.ventilationType = 'Jendela',
    this.hasPurifier = false,
    this.currentPeople = 2,
    this.durationMinutes = 30,
    this.co2StartPpm = 420,
    this.ventilationOn = false,
    this.purifierOn = false,
  });

  double get volumeM3 => areaM2 * heightM;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'preset': preset,
    'areaM2': areaM2,
    'heightM': heightM,
    'maxCapacity': maxCapacity,
    'ventilationType': ventilationType,
    'hasPurifier': hasPurifier,
    'currentPeople': currentPeople,
    'durationMinutes': durationMinutes,
    'co2StartPpm': co2StartPpm,
    'ventilationOn': ventilationOn,
    'purifierOn': purifierOn,
  };

  factory RoomModel.fromJson(Map<String, dynamic> j) => RoomModel(
    id: j['id'] as String,
    name: j['name'] as String,
    preset: (j['preset'] as String?) ?? 'lainnya',
    areaM2: (j['areaM2'] as num).toDouble(),
    heightM: ((j['heightM'] as num?) ?? 3.0).toDouble(),
    maxCapacity: (j['maxCapacity'] as num).toInt(),
    ventilationType: (j['ventilationType'] as String?) ?? 'Jendela',
    hasPurifier: (j['hasPurifier'] as bool?) ?? false,
    currentPeople: ((j['currentPeople'] as num?) ?? 2).toInt(),
    durationMinutes: ((j['durationMinutes'] as num?) ?? 30).toInt(),
    co2StartPpm: ((j['co2StartPpm'] as num?) ?? 420).toDouble(),
    ventilationOn: (j['ventilationOn'] as bool?) ?? false,
    purifierOn: (j['purifierOn'] as bool?) ?? false,
  );
}

/// Satu pilihan tindakan beserta proyeksi hasilnya.
class AirAction {
  final String id; // 'stay', 'ventilate', 'purifier', 'both'
  final String title;
  final int minutes;
  final bool ventilate;
  final bool purifier;
  final int projectedScore;
  final int projectedCo2;

  const AirAction({
    required this.id,
    required this.title,
    required this.minutes,
    required this.ventilate,
    required this.purifier,
    required this.projectedScore,
    required this.projectedCo2,
  });
}

class AirEvaluation {
  final int score; // 0 - 100
  final String status; // 'Aman', 'Perlu Sirkulasi', 'Waspada', 'Tidak Sehat'
  final int estimatedCo2; // ppm
  final double indoorPm25; // ug/m3 (estimasi)
  final double outdoorPm25; // ug/m3
  final int?
  minutesToCo2Limit; // menit sampai 1.000 ppm, null jika tidak tercapai
  final String headline; // kalimat singkat untuk maskot
  final AirAction? best; // null jika tidak perlu tindakan
  final List<AirAction> options; // termasuk 'stay' sebagai pembanding

  const AirEvaluation({
    required this.score,
    required this.status,
    required this.estimatedCo2,
    required this.indoorPm25,
    required this.outdoorPm25,
    required this.minutesToCo2Limit,
    required this.headline,
    required this.best,
    required this.options,
  });
}

class ActionLog {
  final String roomName;
  final String actionTitle;
  final int scoreBefore;
  final int scoreAfter;
  final int points;
  final DateTime timestamp;

  const ActionLog({
    required this.roomName,
    required this.actionTitle,
    required this.scoreBefore,
    required this.scoreAfter,
    required this.points,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'roomName': roomName,
    'actionTitle': actionTitle,
    'scoreBefore': scoreBefore,
    'scoreAfter': scoreAfter,
    'points': points,
    'timestamp': timestamp.toIso8601String(),
  };

  factory ActionLog.fromJson(Map<String, dynamic> j) => ActionLog(
    roomName: j['roomName'] as String,
    actionTitle: j['actionTitle'] as String,
    scoreBefore: (j['scoreBefore'] as num).toInt(),
    scoreAfter: (j['scoreAfter'] as num).toInt(),
    points: ((j['points'] as num?) ?? 10).toInt(),
    timestamp: DateTime.parse(j['timestamp'] as String),
  );
}
