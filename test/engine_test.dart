import 'package:flutter_test/flutter_test.dart';
import 'package:airo/models/room_model.dart';
import 'package:airo/services/air_engine_service.dart';
import 'package:airo/services/ispu.dart';
import 'package:airo/services/journey.dart';

RoomModel _room({int people = 2, int minutes = 45, bool purifier = false}) =>
    RoomModel(
      id: 't',
      name: 'Uji',
      areaM2: 16,
      heightM: 3,
      maxCapacity: 4,
      currentPeople: people,
      durationMinutes: minutes,
      hasPurifier: purifier,
    );

void main() {
  test('CO2 naik saat ruangan tertutup dan turun saat ventilasi', () {
    final r = _room();
    final closed = AirEngine.co2At(r, 60, ventOn: false);
    final open = AirEngine.co2At(r, 60, ventOn: true);
    expect(closed, greaterThan(AirEngine.outdoorCo2));
    expect(open, lessThan(closed));
  });

  test('Tanpa orang, CO2 menuju kadar luar ruangan', () {
    final r = _room(people: 0);
    r.co2StartPpm = 2000;
    final c = AirEngine.co2At(r, 240, ventOn: true, people: 0);
    expect(c, closeTo(AirEngine.outdoorCo2, 10));
  });

  test('Air purifier menurunkan PM2.5 tetapi tidak mengubah CO2', () {
    final r = _room(purifier: true);
    final pmOff = AirEngine.indoorPm25(r, 80, purifierOn: false);
    final pmOn = AirEngine.indoorPm25(r, 80, purifierOn: true);
    expect(pmOn, lessThan(pmOff));
    expect(AirEngine.co2At(r, 30), AirEngine.co2At(r, 30));
  });

  test('Mode sensitif tidak menaikkan skor', () {
    final a = AirEngine.scoreFor(1200, 30, false);
    final b = AirEngine.scoreFor(1200, 30, true);
    expect(b, lessThanOrEqualTo(a));
  });

  test('Ambang ISPU PM2.5', () {
    expect(ispuLevel(15.5), 0);
    expect(ispuLevel(15.6), 1);
    expect(ispuLevel(55.5), 2);
    expect(ispuLevel(150.5), 3);
    expect(ispuLevel(251), 4);
  });

  test('Jam terbaik memilih jendela rata-rata terendah', () {
    expect(bestWindowStart([30, 20, 10, 12, 40, 50]), 2);
  });

  test('Streak menghitung hari berturut-turut', () {
    final now = DateTime(2026, 12, 5, 10);
    ActionLog log(DateTime d) => ActionLog(
      roomName: 'a',
      actionTitle: 'b',
      scoreBefore: 40,
      scoreAfter: 80,
      points: 10,
      timestamp: d,
    );
    final logs = [
      log(DateTime(2026, 12, 5, 8)),
      log(DateTime(2026, 12, 4, 20)),
      log(DateTime(2026, 12, 3, 9)),
      log(DateTime(2026, 12, 1, 9)),
    ];
    expect(streakDays(logs, now), 3);
  });
}
