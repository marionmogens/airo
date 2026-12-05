import 'dart:math';

import 'package:flutter/material.dart';

import '../services/ispu.dart';
import '../theme/airo_theme.dart';

void _drawText(
  Canvas canvas,
  String text,
  Offset offset, {
  double size = 10,
  Color color = AiroColors.muted,
  bool center = false,
}) {
  final tp = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontSize: size,
        color: color,
        fontWeight: FontWeight.w700,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final dx = center ? offset.dx - tp.width / 2 : offset.dx;
  tp.paint(canvas, Offset(dx, offset.dy));
}

class ChartSeries {
  final List<double> values;
  final Color color;
  final bool dashed;
  const ChartSeries(this.values, this.color, {this.dashed = false});
}

/// Grafik proyeksi CO2 dengan pita warna zona kenyamanan.
class Co2Chart extends StatelessWidget {
  final List<ChartSeries> series;
  final int stepMin;
  const Co2Chart({super.key, required this.series, this.stepMin = 5});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.7,
      child: CustomPaint(painter: _Co2Painter(series, stepMin)),
    );
  }
}

class _Co2Painter extends CustomPainter {
  final List<ChartSeries> series;
  final int stepMin;
  _Co2Painter(this.series, this.stepMin);

  @override
  void paint(Canvas canvas, Size size) {
    const left = 38.0;
    const bottomPad = 22.0;
    const topPad = 6.0;
    final w = size.width - left - 4;
    final h = size.height - bottomPad - topPad;

    double maxV = 1600;
    for (final s in series) {
      for (final v in s.values) {
        maxV = max(maxV, v * 1.05);
      }
    }
    const minV = 400.0;
    final yMax = (maxV / 100).ceil() * 100.0;

    double yOf(double v) => topPad + h - (v - minV) / (yMax - minV) * h;

    // Pita zona
    final bands = <List<dynamic>>[
      [minV, 800.0, AiroColors.aman],
      [800.0, 1000.0, AiroColors.sirkulasi],
      [1000.0, 1500.0, AiroColors.waspada],
      [1500.0, yMax, AiroColors.tidakSehat],
    ];
    for (final b in bands) {
      final lo = b[0] as double;
      final hi = b[1] as double;
      final color = b[2] as Color;
      canvas.drawRect(
        Rect.fromLTRB(left, yOf(hi), left + w, yOf(lo)),
        Paint()..color = color.withValues(alpha: 0.10),
      );
    }
    for (final v in [800.0, 1000.0, 1500.0]) {
      _drawText(canvas, v.round().toString(), Offset(2, yOf(v) - 6));
      canvas.drawLine(
        Offset(left, yOf(v)),
        Offset(left + w, yOf(v)),
        Paint()
          ..strokeWidth = 0.6
          ..color = AiroColors.muted.withValues(alpha: 0.35),
      );
    }

    // Sumbu X
    final n = series.isEmpty ? 1 : series.first.values.length;
    double xOf(int i) => left + (n <= 1 ? 0 : i / (n - 1) * w);
    final labels = <int, String>{
      0: 'Sekarang',
      (60 / stepMin).round(): '+1 jam',
      (120 / stepMin).round(): '+2 jam',
      (180 / stepMin).round(): '+3 jam',
    };
    labels.forEach((i, text) {
      if (i < n) {
        _drawText(
          canvas,
          text,
          Offset(xOf(i), size.height - 15),
          center: i != 0,
        );
      }
    });

    // Garis
    for (final s in series) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 3
        ..color = s.color;
      for (int i = 1; i < s.values.length; i++) {
        if (s.dashed && i.isOdd) continue;
        canvas.drawLine(
          Offset(xOf(i - 1), yOf(s.values[i - 1])),
          Offset(xOf(i), yOf(s.values[i])),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Co2Painter old) => true;
}

/// Batang PM2.5 per jam untuk 24 jam ke depan, dengan penanda jam terbaik.
class HourlyBars extends StatelessWidget {
  final List<double> values;
  final int startHour;
  final int bestStart;
  final int window;

  const HourlyBars({
    super.key,
    required this.values,
    required this.startHour,
    required this.bestStart,
    this.window = 2,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 118,
      width: double.infinity,
      child: CustomPaint(
        painter: _BarsPainter(values, startHour, bestStart, window),
      ),
    );
  }
}

class _BarsPainter extends CustomPainter {
  final List<double> values;
  final int startHour;
  final int bestStart;
  final int window;
  _BarsPainter(this.values, this.startHour, this.bestStart, this.window);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    const bottomPad = 18.0;
    final h = size.height - bottomPad;
    final n = values.length;
    final slot = size.width / n;
    final barW = slot * 0.62;
    final maxV = max(60.0, values.reduce(max));

    // Sorotan jendela terbaik
    final hlLeft = bestStart * slot;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(hlLeft, 0, slot * window, h + 2),
        const Radius.circular(8),
      ),
      Paint()..color = AiroColors.sun.withValues(alpha: 0.35),
    );

    for (int i = 0; i < n; i++) {
      final v = values[i];
      final bh = max(3.0, v / maxV * (h - 4));
      final x = i * slot + (slot - barW) / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, h - bh, barW, bh),
          const Radius.circular(3),
        ),
        Paint()..color = AiroColors.forIspu(ispuLevel(v)),
      );
      if (i % 6 == 0) {
        final hour = (startHour + i) % 24;
        _drawText(
          canvas,
          hour.toString().padLeft(2, '0'),
          Offset(i * slot + slot / 2, h + 4),
          center: true,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BarsPainter old) => true;
}
