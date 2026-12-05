import 'dart:math';

import '../models/room_model.dart';

/// Mesin perhitungan kualitas udara dalam ruangan (murni Dart).
///
/// CO2 memakai persamaan keseimbangan massa satu zona (well-mixed):
///   C(t) = Cout + (C0 - Cout)·e^(-λt) + (G/λ)·(1 - e^(-λt))
/// dengan λ = pergantian udara per menit (ACH/60) dan G = laju tambahan ppm
/// per menit dari napas penghuni. Partikel PM2.5 dalam ruangan diestimasi dari
/// kondisi tunak: Cin = Cout·P·λv / (λv + k + λp).
///
/// Semua konstanta adalah asumsi awal dan harus dikalibrasi/divalidasi
/// (mis. dengan sensor CO2 pembanding) sebelum diklaim akurat di proposal.
class AirEngine {
  static const double outdoorCo2 = 420; // ppm
  static const double co2LitersPerPersonPerMin = 0.3; // aktivitas ringan
  static const double closedAch = 0.3; // kebocoran alami, jendela tertutup
  static const double purifierAch = 3.0; // setara CADR/volume, hanya PM
  static const double penetration = 0.8; // fraksi PM luar yang masuk
  static const double depositionPerHour = 0.4; // PM menempel di permukaan
  static const double co2Limit = 1000; // ppm, batas kenyamanan umum
  static const double ispuPolluted = 55.4; // PM2.5 batas "tidak sehat"

  /// Pergantian udara segar per jam.
  static double freshAch(RoomModel r, bool ventOn) {
    if (!ventOn) return closedAch;
    switch (r.ventilationType) {
      case 'Exhaust Fan':
        return 4.5;
      case 'Pintu':
        return 2.0;
      default:
        return 3.5; // Jendela
    }
  }

  /// CO2 (ppm) setelah [minutes] menit, dimulai dari [startPpm].
  static double co2At(
    RoomModel r,
    double minutes, {
    bool? ventOn,
    double? startPpm,
    int? people,
  }) {
    final lambda = freshAch(r, ventOn ?? r.ventilationOn) / 60.0;
    final p = people ?? r.currentPeople;
    final g = p * (co2LitersPerPersonPerMin / 1000.0) / r.volumeM3 * 1e6;
    final c0 = startPpm ?? r.co2StartPpm;
    final decay = exp(-lambda * minutes);
    final c =
        outdoorCo2 + (c0 - outdoorCo2) * decay + (g / lambda) * (1 - decay);
    return max(outdoorCo2, min(5000.0, c));
  }

  /// Estimasi PM2.5 dalam ruangan (µg/m³). Air purifier hanya menurunkan PM,
  /// bukan CO2.
  static double indoorPm25(
    RoomModel r,
    double outdoor, {
    bool? ventOn,
    bool? purifierOn,
  }) {
    final lv = freshAch(r, ventOn ?? r.ventilationOn);
    final usePurifier = r.hasPurifier && (purifierOn ?? r.purifierOn);
    final lp = usePurifier ? purifierAch : 0.0;
    return outdoor * penetration * lv / (lv + depositionPerHour + lp);
  }

  static double _interp(double x, List<List<double>> pts) {
    if (x <= pts.first[0]) return pts.first[1];
    for (int i = 1; i < pts.length; i++) {
      if (x <= pts[i][0]) {
        final a = pts[i - 1];
        final b = pts[i];
        return a[1] + (b[1] - a[1]) * (x - a[0]) / (b[0] - a[0]);
      }
    }
    return pts.last[1];
  }

  static int scoreFor(double co2, double pm25, bool sensitive) {
    final co2Pen = _interp(co2, const [
      [600, 0],
      [800, 5],
      [1000, 20],
      [1500, 40],
      [2500, 60],
    ]);
    final pmPen = _interp(pm25, const [
      [0, 0],
      [15.5, 5],
      [55.4, 20],
      [150.4, 35],
      [250, 40],
    ]);
    final factor = sensitive ? 1.25 : 1.0;
    final raw = (100 - (co2Pen + pmPen) * factor).round();
    return max(5, min(100, raw));
  }

  static String statusFor(int score) {
    if (score >= 80) return 'Aman';
    if (score >= 60) return 'Perlu Sirkulasi';
    if (score >= 40) return 'Waspada';
    return 'Tidak Sehat';
  }

  /// Menit dari sekarang sampai CO2 mencapai 1.000 ppm (kondisi saat ini).
  static int? minutesToLimit(RoomModel r) {
    final now = co2At(r, r.durationMinutes.toDouble());
    if (now >= co2Limit) return 0;
    for (int t = 1; t <= 240; t++) {
      if (co2At(r, t.toDouble(), startPpm: now) >= co2Limit) return t;
    }
    return null;
  }

  /// Kurva CO2 mulai dari kondisi sekarang.
  static List<double> co2Curve(
    RoomModel r, {
    required bool ventOn,
    int horizonMin = 180,
    int stepMin = 5,
  }) {
    final now = co2At(r, r.durationMinutes.toDouble());
    final out = <double>[];
    for (int t = 0; t <= horizonMin; t += stepMin) {
      out.add(co2At(r, t.toDouble(), startPpm: now, ventOn: ventOn));
    }
    return out;
  }

  static String ventVerb(RoomModel r) {
    switch (r.ventilationType) {
      case 'Exhaust Fan':
        return 'Nyalakan exhaust fan';
      case 'Pintu':
        return 'Buka pintu';
      default:
        return 'Buka jendela';
    }
  }

  static AirAction _project(
    RoomModel r,
    double outdoor,
    bool sensitive,
    double nowCo2,
    String id,
    String title,
    int minutes,
    bool vent,
    bool pur,
  ) {
    final co2After = co2At(
      r,
      minutes.toDouble(),
      startPpm: nowCo2,
      ventOn: vent,
    );
    final pm = indoorPm25(r, outdoor, ventOn: vent, purifierOn: pur);
    return AirAction(
      id: id,
      title: title,
      minutes: minutes,
      ventilate: vent,
      purifier: pur,
      projectedScore: scoreFor(co2After, pm, sensitive),
      projectedCo2: co2After.round(),
    );
  }

  static AirEvaluation evaluate({
    required RoomModel room,
    required double outdoorPm25,
    required bool sensitive,
  }) {
    final nowCo2 = co2At(room, room.durationMinutes.toDouble());
    final pmIn = indoorPm25(room, outdoorPm25);
    final score = scoreFor(nowCo2, pmIn, sensitive);
    final status = statusFor(score);
    final minutes = score >= 60 ? 10 : 15;

    final stay = _project(
      room,
      outdoorPm25,
      sensitive,
      nowCo2,
      'stay',
      'Dibiarkan seperti sekarang',
      minutes,
      room.ventilationOn,
      room.purifierOn,
    );
    final ventilate = _project(
      room,
      outdoorPm25,
      sensitive,
      nowCo2,
      'ventilate',
      ventVerb(room),
      minutes,
      true,
      false,
    );

    final options = <AirAction>[stay, ventilate];
    if (room.hasPurifier) {
      options.add(
        _project(
          room,
          outdoorPm25,
          sensitive,
          nowCo2,
          'purifier',
          'Nyalakan air purifier',
          minutes,
          false,
          true,
        ),
      );
      options.add(
        _project(
          room,
          outdoorPm25,
          sensitive,
          nowCo2,
          'both',
          '${ventVerb(room)} + purifier',
          minutes,
          true,
          true,
        ),
      );
    }

    AirAction? best;
    if (score < 80) {
      for (final o in options) {
        if (o.id == 'stay') continue;
        if (best == null || o.projectedScore > best.projectedScore) best = o;
      }
      if (best != null && best.projectedScore <= score) best = null;
    }

    final polluted = outdoorPm25 > ispuPolluted;
    String headline;
    if (score >= 80) {
      headline = 'Udara di ${room.name} segar. Pertahankan ya!';
    } else if (polluted && best != null && !best.ventilate) {
      headline = 'Udara luar sedang kotor, jangan buka jendela dulu. Pakai purifier ya.';
    } else if (polluted && best == null) {
      headline = 'Udara luar sedang kotor. Tahan dulu membuka jendela, kurangi lama berada di ruangan.';
    } else if (score >= 60) {
      headline = 'Mulai agak pengap nih. Yuk segarkan sebentar.';
    } else if (score >= 40) {
      headline = 'Ruangan pengap, konsentrasi bisa menurun. Segarkan sekarang.';
    } else {
      headline = 'Udara sudah tidak sehat. Segarkan secepatnya!';
    }

    return AirEvaluation(
      score: score,
      status: status,
      estimatedCo2: nowCo2.round(),
      indoorPm25: pmIn,
      outdoorPm25: outdoorPm25,
      minutesToCo2Limit: minutesToLimit(room),
      headline: headline,
      best: best,
      options: options,
    );
  }
}
