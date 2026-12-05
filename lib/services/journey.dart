import 'dart:math';

import '../models/room_model.dart';

/// Gamifikasi: level maskot, streak harian, dan lencana (murni Dart).

class AroLevel {
  final String name;
  final int minPoints;
  const AroLevel(this.name, this.minPoints);
}

const List<AroLevel> aroLevels = [
  AroLevel('Tunas', 0),
  AroLevel('Daun Muda', 50),
  AroLevel('Pohon Kecil', 150),
  AroLevel('Pohon Rindang', 300),
];

int levelIndex(int points) {
  int idx = 0;
  for (int i = 0; i < aroLevels.length; i++) {
    if (points >= aroLevels[i].minPoints) idx = i;
  }
  return idx;
}

int pointsFor(int before, int after) =>
    10 + max(0, min(10, (after - before) ~/ 4));

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

int streakDays(List<ActionLog> logs, DateTime now) {
  final days = logs.map((l) => _day(l.timestamp)).toSet();
  DateTime cursor = _day(now);
  if (!days.contains(cursor)) {
    cursor = cursor.subtract(const Duration(days: 1));
    if (!days.contains(cursor)) return 0;
  }
  int streak = 0;
  while (days.contains(cursor)) {
    streak++;
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  return streak;
}

class AiroBadge {
  final String title;
  final String desc;
  final bool unlocked;
  const AiroBadge(this.title, this.desc, this.unlocked);
}

List<AiroBadge> badgesFor(List<ActionLog> logs, int streak) {
  final bigGain = logs.any((l) => l.scoreAfter - l.scoreBefore >= 25);
  return [
    AiroBadge(
      'Napas Pertama',
      'Selesaikan 1 tindakan sirkulasi',
      logs.isNotEmpty,
    ),
    AiroBadge('Rajin Menyegarkan', 'Selesaikan 10 tindakan', logs.length >= 10),
    AiroBadge('Tiga Hari Berturut', 'Streak 3 hari', streak >= 3),
    AiroBadge('Penyelamat Udara', 'Naikkan skor 25 poin sekaligus', bigGain),
  ];
}
