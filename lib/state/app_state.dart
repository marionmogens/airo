import 'package:flutter/foundation.dart';

import '../models/place.dart';
import '../models/room_model.dart';
import '../services/air_engine_service.dart';
import '../services/journey.dart';
import '../services/outdoor_air_service.dart';
import '../services/storage_service.dart';

class ActionResult {
  final int before;
  final int after;
  final int points;
  final int streak;
  final bool levelUp;
  final String levelName;
  const ActionResult({
    required this.before,
    required this.after,
    required this.points,
    required this.streak,
    required this.levelUp,
    required this.levelName,
  });
}

class AppState extends ChangeNotifier {
  final StorageService _storage;

  AppState({String userId = 'guest'}) : _storage = StorageService(userId);

  List<RoomModel> rooms = [];
  List<ActionLog> logs = [];
  int activeRoomIndex = 0;
  bool sensitive = false;
  Place? place;
  List<Place> recentPlaces = [];
  OutdoorAir outdoor = OutdoorAir.fallback();
  bool loadingOutdoor = false;
  bool ready = false;

  RoomModel get activeRoom => rooms[activeRoomIndex];
  int get points => logs.fold(0, (sum, l) => sum + l.points);
  int get level => levelIndex(points);
  int get streak => streakDays(logs, DateTime.now());

  AirEvaluation get evaluation => AirEngine.evaluate(
    room: activeRoom,
    outdoorPm25: outdoor.pm25,
    sensitive: sensitive,
  );

  Future<void> init() async {
    final data = await _storage.read();
    if (data != null) {
      try {
        rooms = (data['rooms'] as List)
            .map((e) => RoomModel.fromJson(e as Map<String, dynamic>))
            .toList();
        logs = (data['logs'] as List)
            .map((e) => ActionLog.fromJson(e as Map<String, dynamic>))
            .toList();
        sensitive = (data['sensitive'] as bool?) ?? false;
        final pj = data['place'];
        if (pj is Map<String, dynamic>) place = Place.fromJson(pj);
        recentPlaces = ((data['recentPlaces'] as List?) ?? [])
            .map((e) => Place.fromJson(e as Map<String, dynamic>))
            .toList();
        activeRoomIndex = ((data['activeRoomIndex'] as num?) ?? 0).toInt();
      } catch (_) {
        rooms = [];
        logs = [];
      }
    }
    if (rooms.isEmpty) rooms = _defaultRooms();
    if (activeRoomIndex < 0 || activeRoomIndex >= rooms.length) {
      activeRoomIndex = 0;
    }
    ready = true;
    notifyListeners();
    if (place != null) refreshOutdoor();
  }

  List<RoomModel> _defaultRooms() => [
    RoomModel(
      id: 'r1',
      name: 'Kamar Tidur',
      preset: 'kamar',
      areaM2: 12,
      heightM: 3.0,
      maxCapacity: 3,
      currentPeople: 2,
      durationMinutes: 45,
    ),
    RoomModel(
      id: 'r2',
      name: 'Ruang Kelas',
      preset: 'kelas',
      areaM2: 48,
      heightM: 3.2,
      maxCapacity: 40,
      ventilationType: 'Exhaust Fan',
      currentPeople: 28,
      durationMinutes: 40,
    ),
  ];

  Future<void> refreshOutdoor() async {
    final p = place;
    if (p == null) return;
    loadingOutdoor = true;
    notifyListeners();
    outdoor = await OutdoorAirService.fetch(p);
    loadingOutdoor = false;
    notifyListeners();
  }

  /// Panggil setelah mengubah properti ruangan/pengaturan secara langsung.
  void touch() {
    notifyListeners();
    _save();
  }

  void selectRoom(int i) {
    activeRoomIndex = i;
    touch();
  }

  void setSensitive(bool v) {
    sensitive = v;
    touch();
  }

  void setPlace(Place p) {
    place = p;
    recentPlaces.removeWhere((x) => x.sameAs(p));
    recentPlaces.insert(0, p);
    if (recentPlaces.length > 5) recentPlaces = recentPlaces.sublist(0, 5);
    outdoor = OutdoorAir.fallback();
    touch();
    refreshOutdoor();
  }

  void addRoom(RoomModel r) {
    rooms.add(r);
    activeRoomIndex = rooms.length - 1;
    touch();
  }

  void removeRoom(int i) {
    if (rooms.length <= 1) return;
    rooms.removeAt(i);
    if (activeRoomIndex >= rooms.length) activeRoomIndex = rooms.length - 1;
    touch();
  }

  /// Mulai sesi baru dengan udara segar (CO2 kembali ke kadar luar ruangan).
  void startFreshSession() {
    final r = activeRoom;
    r.co2StartPpm = AirEngine.outdoorCo2;
    r.durationMinutes = 0;
    r.ventilationOn = false;
    r.purifierOn = false;
    touch();
  }

  ActionResult completeAction(AirAction action) {
    final room = activeRoom;
    final before = evaluation.score;
    final levelBefore = level;

    final nowCo2 = AirEngine.co2At(room, room.durationMinutes.toDouble());
    final co2After = AirEngine.co2At(
      room,
      action.minutes.toDouble(),
      startPpm: nowCo2,
      ventOn: action.ventilate,
    );
    room.co2StartPpm = co2After;
    room.durationMinutes = 0;
    room.ventilationOn = false;
    room.purifierOn = room.hasPurifier && action.purifier;

    final after = evaluation.score;
    final pts = pointsFor(before, after);
    logs.insert(
      0,
      ActionLog(
        roomName: room.name,
        actionTitle: action.title,
        scoreBefore: before,
        scoreAfter: after,
        points: pts,
        timestamp: DateTime.now(),
      ),
    );
    touch();
    return ActionResult(
      before: before,
      after: after,
      points: pts,
      streak: streak,
      levelUp: level > levelBefore,
      levelName: aroLevels[level].name,
    );
  }

  Future<void> _save() => _storage.write({
    'rooms': rooms.map((r) => r.toJson()).toList(),
    'logs': logs.map((l) => l.toJson()).toList(),
    'sensitive': sensitive,
    'place': place?.toJson(),
    'recentPlaces': recentPlaces.map((x) => x.toJson()).toList(),
    'activeRoomIndex': activeRoomIndex,
  });
}
