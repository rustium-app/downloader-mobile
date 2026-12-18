import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme.dart';

/// The website's Stream sphere: thirty thin rings of light turning slowly in their own tilts.
/// Used while the app searches (TVs) or measures (speed test).
class StreamOrb extends StatefulWidget {
  const StreamOrb({super.key, this.size = 150, this.energy = 0.5});
  final double size;

  /// 0 to 1: how bright and quick the light is (the speed test raises it with the speed).
  final double energy;

  @override
  State<StreamOrb> createState() => _StreamOrbState();
}

class _StreamOrbState extends State<StreamOrb> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 40))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: widget.size,
    height: widget.size,
    child: RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => CustomPaint(painter: _OrbPainter(_c.value * 40, widget.energy.clamp(0, 1))),
      ),
    ),
  );
}

class _OrbPainter extends CustomPainter {
  _OrbPainter(this.t, this.energy);
  final double t, energy;

  Color _ramp(double f) {
    final stops = Rc.ramp;
    final p = (f % 1) * (stops.length - 1);
    final i = p.floor().clamp(0, stops.length - 2);
    return Color.lerp(stops[i], stops[i + 1], p - i)!;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide * 0.38;
    final speed = 0.6 + energy;
    canvas.drawCircle(
      c,
      r * 1.7,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Rc.n4.withValues(alpha: 0.16 + 0.12 * energy),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r * 1.7)),
    );
    for (var i = 0; i < 30; i++) {
      final tilt = i / 30 * math.pi + t * 0.12 * speed;
      final lean = 0.5 * math.sin(i * 1.7 + t * 0.2 * speed);
      final path = Path();
      for (var k = 0; k <= 44; k++) {
        final a = k / 44 * math.pi * 2;
        final rr = r * (1 + 0.035 * math.sin(a * 3 + i + t * 0.8 * speed));
        final x = math.cos(a) * rr, y = math.sin(a) * rr * math.cos(tilt);
        final px = c.dx + x * math.cos(lean) - y * math.sin(lean);
        final py = c.dy + x * math.sin(lean) + y * math.cos(lean);
        k == 0 ? path.moveTo(px, py) : path.lineTo(px, py);
      }
      final hot = i % 5 == 0;
      final color = hot ? Rc.pink : _ramp(i / 30 + t * 0.02);
      final alpha = (0.2 + 0.36 * math.pow(0.5 + 0.5 * math.sin(t * 0.7 * speed + i * 0.9), 3)) * (0.7 + 0.3 * energy);
      if (hot) {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..color = color.withValues(alpha: alpha * 0.5)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = color.withValues(alpha: alpha.toDouble()),
      );
    }
  }

  @override
  bool shouldRepaint(_OrbPainter o) => o.t != t || o.energy != energy;
}
