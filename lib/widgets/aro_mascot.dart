import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/airo_theme.dart';

enum AroMood { happy, calm, worried, sick }

AroMood moodForStatus(String status) {
  switch (status) {
    case 'Aman':
      return AroMood.happy;
    case 'Perlu Sirkulasi':
      return AroMood.calm;
    case 'Waspada':
      return AroMood.worried;
    default:
      return AroMood.sick;
  }
}

/// Aro, maskot Airo: awan kecil dengan tunas di kepala.
/// Ekspresinya mengikuti kualitas udara. Tunasnya segar saat udara bersih dan
/// layu saat udara buruk.
class AroMascot extends StatefulWidget {
  final AroMood mood;
  final double size;
  final bool animate;

  const AroMascot({
    super.key,
    required this.mood,
    this.size = 120,
    this.animate = true,
  });

  @override
  State<AroMascot> createState() => _AroMascotState();
}

class _AroMascotState extends State<AroMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 4));
    if (widget.animate) _c.repeat();
  }

  @override
  void didUpdateWidget(covariant AroMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_c.isAnimating) {
      _c.repeat();
    } else if (!widget.animate && _c.isAnimating) {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(
          painter: AroPainter(mood: widget.mood, t: _c.value),
        ),
      ),
    );
  }
}

class AroPainter extends CustomPainter {
  final AroMood mood;
  final double t; // 0..1 siklus animasi

  AroPainter({required this.mood, required this.t});

  static const _ink = AiroColors.ink;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final float = sin(t * 2 * pi) * 0.018 * s;
    Offset p(double x, double y) => Offset(x * s, y * s + float);

    // Bayangan di bawah (tidak ikut melayang, mengecil saat naik).
    final shadowScale = 1 - sin(t * 2 * pi) * 0.06;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0.5 * s, 0.93 * s),
        width: 0.42 * s * shadowScale,
        height: 0.06 * s,
      ),
      Paint()..color = _ink.withValues(alpha: 0.10),
    );

    // Badan awan: gabungan lingkaran.
    final circles = <List<double>>[
      [0.50, 0.60, 0.26],
      [0.31, 0.63, 0.17],
      [0.69, 0.63, 0.17],
      [0.40, 0.48, 0.16],
      [0.61, 0.46, 0.18],
    ];
    Path body = Path()
      ..addOval(
        Rect.fromCircle(
          center: p(circles[0][0], circles[0][1]),
          radius: circles[0][2] * s,
        ),
      );
    for (int i = 1; i < circles.length; i++) {
      final c = circles[i];
      body = Path.combine(
        PathOperation.union,
        body,
        Path()
          ..addOval(Rect.fromCircle(center: p(c[0], c[1]), radius: c[2] * s)),
      );
    }

    final sick = mood == AroMood.sick;
    final top = sick ? const Color(0xFFF1F5F5) : Colors.white;
    final bottom = sick ? const Color(0xFFD5E2E4) : const Color(0xFFDDF2F6);
    final bounds = Rect.fromLTWH(0, 0.3 * s, s, 0.6 * s);
    canvas.drawPath(
      body,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ).createShader(bounds),
    );
    canvas.drawPath(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.012 * s
        ..color = _ink.withValues(alpha: 0.18),
    );

    _drawSprout(canvas, s, p);

    // Pipi
    if (!sick) {
      final cheek = Paint()
        ..color = const Color(0xFFFF9DA7).withValues(alpha: 0.55);
      for (final x in [0.30, 0.70]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: p(x, 0.655),
            width: 0.075 * s,
            height: 0.048 * s,
          ),
          cheek,
        );
      }
    }

    // Kedip singkat di sekitar t = 0.80..0.84
    final blinking = t > 0.80 && t < 0.84;
    _drawEyes(canvas, s, p, blinking);
    _drawMouthAndExtras(canvas, s, p);

    if (mood == AroMood.happy) _drawSparkles(canvas, s, p);
  }

  void _drawSprout(Canvas canvas, double s, Offset Function(double, double) p) {
    final wilted = mood == AroMood.sick;
    final leafColor = wilted
        ? const Color(0xFFA9B77A)
        : const Color(0xFF5CCB7A);
    final stem = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 0.02 * s
      ..color = wilted ? const Color(0xFF8A9A5B) : const Color(0xFF3FA95E);
    final path = Path()
      ..moveTo(p(0.50, 0.31).dx, p(0.50, 0.31).dy)
      ..quadraticBezierTo(
        p(0.48, 0.24).dx,
        p(0.48, 0.24).dy,
        p(0.50, 0.19).dx,
        p(0.50, 0.19).dy,
      );
    canvas.drawPath(path, stem);

    // Daun kanan dan kiri; layu = menunduk.
    final rightAngle = wilted ? 1.1 : -0.45;
    final leftAngle = wilted ? pi - 1.1 : pi + 0.45;
    _leaf(canvas, s, p(0.50, 0.19), rightAngle, leafColor);
    _leaf(canvas, s, p(0.50, 0.21), leftAngle, leafColor);
  }

  void _leaf(Canvas canvas, double s, Offset base, double angle, Color color) {
    final len = 0.16 * s;
    final w = 0.065 * s;
    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(len * 0.5, -w, len, 0)
      ..quadraticBezierTo(len * 0.5, w, 0, 0);
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(angle);
    canvas.drawPath(path, Paint()..color = color);
    canvas.restore();
  }

  void _drawEyes(
    Canvas canvas,
    double s,
    Offset Function(double, double) p,
    bool blink,
  ) {
    final ink = Paint()..color = _ink;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 0.016 * s
      ..color = _ink;

    for (final x in [0.41, 0.59]) {
      final c = p(x, 0.575);
      if (mood == AroMood.sick || blink) {
        // Mata lelah / terpejam: garis lengkung ke bawah.
        final path = Path()
          ..moveTo(c.dx - 0.03 * s, c.dy)
          ..quadraticBezierTo(c.dx, c.dy + 0.025 * s, c.dx + 0.03 * s, c.dy);
        canvas.drawPath(path, line);
      } else {
        canvas.drawOval(
          Rect.fromCenter(center: c, width: 0.07 * s, height: 0.09 * s),
          ink,
        );
        canvas.drawCircle(
          c + Offset(-0.01 * s, -0.016 * s),
          0.012 * s,
          Paint()..color = Colors.white,
        );
      }
    }

    if (mood == AroMood.worried || mood == AroMood.sick) {
      // Alis cemas: miring ke atas di bagian tengah.
      canvas.drawLine(p(0.35, 0.52), p(0.45, 0.495), line);
      canvas.drawLine(p(0.65, 0.52), p(0.55, 0.495), line);
    }
  }

  void _drawMouthAndExtras(
    Canvas canvas,
    double s,
    Offset Function(double, double) p,
  ) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 0.016 * s
      ..color = _ink;

    switch (mood) {
      case AroMood.happy:
        final path = Path()
          ..moveTo(p(0.44, 0.665).dx, p(0.44, 0.665).dy)
          ..quadraticBezierTo(
            p(0.50, 0.745).dx,
            p(0.50, 0.745).dy,
            p(0.56, 0.665).dx,
            p(0.56, 0.665).dy,
          );
        canvas.drawPath(path, line);
        break;
      case AroMood.calm:
        final path = Path()
          ..moveTo(p(0.46, 0.675).dx, p(0.46, 0.675).dy)
          ..quadraticBezierTo(
            p(0.50, 0.705).dx,
            p(0.50, 0.705).dy,
            p(0.54, 0.675).dx,
            p(0.54, 0.675).dy,
          );
        canvas.drawPath(path, line);
        break;
      case AroMood.worried:
        final path = Path()
          ..moveTo(p(0.45, 0.70).dx, p(0.45, 0.70).dy)
          ..quadraticBezierTo(
            p(0.475, 0.68).dx,
            p(0.475, 0.68).dy,
            p(0.50, 0.70).dx,
            p(0.50, 0.70).dy,
          )
          ..quadraticBezierTo(
            p(0.525, 0.72).dx,
            p(0.525, 0.72).dy,
            p(0.55, 0.70).dx,
            p(0.55, 0.70).dy,
          );
        canvas.drawPath(path, line);
        // Tetes keringat
        final drop = Path()
          ..moveTo(p(0.80, 0.40).dx, p(0.80, 0.40).dy)
          ..quadraticBezierTo(
            p(0.84, 0.47).dx,
            p(0.84, 0.47).dy,
            p(0.80, 0.50).dx,
            p(0.80, 0.50).dy,
          )
          ..quadraticBezierTo(
            p(0.76, 0.47).dx,
            p(0.76, 0.47).dy,
            p(0.80, 0.40).dx,
            p(0.80, 0.40).dy,
          );
        canvas.drawPath(drop, Paint()..color = const Color(0xFF7CC8E8));
        break;
      case AroMood.sick:
        // Masker
        final mask = RRect.fromRectAndRadius(
          Rect.fromLTRB(
            p(0.35, 0.64).dx,
            p(0.35, 0.64).dy,
            p(0.65, 0.78).dx,
            p(0.65, 0.78).dy,
          ),
          Radius.circular(0.05 * s),
        );
        canvas.drawRRect(mask, Paint()..color = const Color(0xFFBFE7E2));
        canvas.drawRRect(
          mask,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.010 * s
            ..color = AiroColors.primaryDark.withValues(alpha: 0.5),
        );
        for (final dy in [0.69, 0.73]) {
          canvas.drawLine(
            p(0.39, dy),
            p(0.61, dy),
            Paint()
              ..strokeWidth = 0.008 * s
              ..color = AiroColors.primaryDark.withValues(alpha: 0.35),
          );
        }
        // Tali masker
        final strap = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.008 * s
          ..color = AiroColors.primaryDark.withValues(alpha: 0.4);
        canvas.drawLine(p(0.35, 0.68), p(0.29, 0.64), strap);
        canvas.drawLine(p(0.65, 0.68), p(0.71, 0.64), strap);
        break;
    }
  }

  void _drawSparkles(
    Canvas canvas,
    double s,
    Offset Function(double, double) p,
  ) {
    final a = 0.55 + 0.45 * sin(t * 2 * pi);
    final paint = Paint()..color = AiroColors.sun.withValues(alpha: a);
    for (final c in [const Offset(0.17, 0.34), const Offset(0.85, 0.30)]) {
      final o = p(c.dx, c.dy);
      final r = 0.035 * s;
      final star = Path()
        ..moveTo(o.dx, o.dy - r)
        ..lineTo(o.dx + r * 0.3, o.dy - r * 0.3)
        ..lineTo(o.dx + r, o.dy)
        ..lineTo(o.dx + r * 0.3, o.dy + r * 0.3)
        ..lineTo(o.dx, o.dy + r)
        ..lineTo(o.dx - r * 0.3, o.dy + r * 0.3)
        ..lineTo(o.dx - r, o.dy)
        ..lineTo(o.dx - r * 0.3, o.dy - r * 0.3)
        ..close();
      canvas.drawPath(star, paint);
    }
  }

  @override
  bool shouldRepaint(covariant AroPainter old) =>
      old.mood != mood || old.t != t;
}
