import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import 'theme.dart';
import 'widgets.dart';

/// The speed test dial: a 240 degree arc on a log scale (1 to 1000 Mbps), lit with the neon
/// ramp up to the reading, with light flowing along the lit part like fibre, and a fine needle.
class SpeedGauge extends StatefulWidget {
  const SpeedGauge({super.key, required this.mbps, required this.label, required this.unit, this.caption, this.size = 280, this.live = false});
  final double mbps;
  final String label, unit;
  final String? caption;
  final double size;
  final bool live;

  @override
  State<SpeedGauge> createState() => _SpeedGaugeState();
}

class _SpeedGaugeState extends State<SpeedGauge> with SingleTickerProviderStateMixin {
  late final AnimationController _flow = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();

  @override
  void dispose() {
    _flow.dispose();
    super.dispose();
  }

  static double position(double mbps) {
    if (mbps <= 1) return (mbps.clamp(0, 1)) * 0.08;
    return (0.08 + 0.92 * (math.log(mbps) / math.log(1000))).clamp(0, 1);
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: position(widget.mbps)),
    duration: const Duration(milliseconds: 700),
    curve: Curves.easeOutCubic,
    builder: (_, p, _) => SizedBox(
      width: widget.size,
      height: widget.size * 0.86,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _flow,
                builder: (_, _) => CustomPaint(painter: _GaugePainter(p, _flow.value, widget.live, context.l.gaugeOneGigabit)),
              ),
            ),
          ),
          Positioned(
            top: widget.size * 0.34,
            child: Column(
              children: [
                widget.live || widget.mbps > 0
                    ? NeonText(widget.label, style: fig(widget.size * 0.17, weight: FontWeight.w700))
                    : Text(
                        widget.label,
                        style: fig(widget.size * 0.17, weight: FontWeight.w700, color: Rc.faint),
                      ),
                Text(widget.unit, style: fig(13, color: Rc.soft)),
                if (widget.caption != null) ...[const SizedBox(height: 6), Text(widget.caption!, style: txt(11.5, color: Rc.muted))],
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.p, this.flow, this.live, this.gig);
  final double p, flow;
  final bool live;

  /// The label of the last mark (1000 Mbps), in the app's language.
  final String gig;

  static const _start = math.pi * 5 / 6; // 150 degrees
  static const _sweep = math.pi * 4 / 3; // 240 degrees
  static const _marks = [1, 5, 10, 25, 50, 100, 250, 500, 1000];

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.width / 2);
    final r = size.width * 0.42;
    final rect = Rect.fromCircle(center: c, radius: r);
    // Track.
    canvas.drawArc(
      rect,
      _start,
      _sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..color = Rc.track,
    );
    // Ticks and labels.
    for (final m in _marks) {
      final a = _start + _sweep * _SpeedGaugeState.position(m.toDouble());
      final o = c + Offset(math.cos(a), math.sin(a)) * (r - 16);
      final i = c + Offset(math.cos(a), math.sin(a)) * (r - 22);
      canvas.drawLine(
        i,
        o,
        Paint()
          ..color = Rc.faint
          ..strokeWidth = 1,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: m >= 1000 ? gig : '$m',
          style: fig(9.5, color: Rc.muted),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final l = c + Offset(math.cos(a), math.sin(a)) * (r - 34);
      tp.paint(canvas, l - Offset(tp.width / 2, tp.height / 2));
    }
    if (p <= 0.001) return;
    final sweep = _sweep * p;
    final shader = SweepGradient(
      startAngle: _start,
      endAngle: _start + _sweep,
      colors: Rc.ramp,
      stops: Rc.rampStops,
      transform: const GradientRotation(0),
    ).createShader(rect);
    // Glow, then the lit arc.
    canvas.drawArc(
      rect,
      _start,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18
        ..strokeCap = StrokeCap.round
        ..shader = shader
        ..color = Colors.white.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawArc(
      rect,
      _start,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..shader = shader,
    );
    // Fibre: thin strands running along the lit arc, light travelling through them.
    for (var k = 0; k < 5; k++) {
      final rr = r + 12 + k * 3.0;
      final path = Path()..addArc(Rect.fromCircle(center: c, radius: rr), _start, sweep);
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7
          ..shader = shader
          ..color = Colors.white.withValues(alpha: 0.25 + 0.1 * k),
      );
      if (live) {
        final head = (flow + k * 0.19) % 1;
        final a0 = _start + sweep * head;
        canvas.drawArc(
          Rect.fromCircle(center: c, radius: rr),
          a0,
          math.min(0.25, sweep * (1 - head)),
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..strokeCap = StrokeCap.round
            ..color = Colors.white.withValues(alpha: 0.8)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
        );
      }
    }
    // The needle.
    final a = _start + sweep;
    final tip = c + Offset(math.cos(a), math.sin(a)) * (r - 6);
    final base = c + Offset(math.cos(a), math.sin(a)) * (r * 0.62);
    canvas.drawLine(
      base,
      tip,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      tip,
      4,
      Paint()
        ..color = Colors.white
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
  }

  @override
  bool shouldRepaint(_GaugePainter o) => o.p != p || o.flow != flow || o.live != live || o.gig != gig;
}
