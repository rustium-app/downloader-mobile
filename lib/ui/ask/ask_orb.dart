import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme.dart';

/// What Just ask's face is doing, as on the computer.
enum OrbMood { idle, listening, thinking, done, unsure }

/// One frame of the face; eases from mood to mood (the computer's ask/face.rs).
class OrbLook {
  const OrbLook({required this.t, required this.glow, required this.swell, required this.size, required this.sweep, required this.warm});

  /// A still frame, for the top bar.
  static const still = OrbLook(t: 4.2, glow: 1, swell: 1, size: 1, sweep: 0, warm: 0);

  /// The clock the rings turn by; brightness; how far the rings swell from round; the ball's
  /// size; a light running round the rings (thinking); a warm tint (unsure).
  final double t, glow, swell, size, sweep, warm;
}

/// Just ask's face: the website's Stream orb, thirty thin rings of neon light, every fifth one
/// pink, turning slowly, lit from inside with a neon glow round it and a lit rim (the computer's
/// ask/face.rs on launch/integration). Idle turns gently, listening follows the voice, thinking
/// turns faster with a light running round, done brightens once and settles. No bounces.
class AskOrb extends StatefulWidget {
  const AskOrb({super.key, this.size = 64, this.mood = OrbMood.idle, this.level = 0, this.stamp = 0, this.still = false});
  final double size;
  final OrbMood mood;

  /// The voice's loudness, 0 to 1, while listening.
  final double level;

  /// Counts answers, so a second "done" brightens again.
  final int stamp;

  /// Draw one still frame (the top bar's icon).
  final bool still;

  @override
  State<AskOrb> createState() => _AskOrbState();
}

class _AskOrbState extends State<AskOrb> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  OrbLook _look = OrbLook.still;
  Duration? _last;
  DateTime _since = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (!widget.still) _ticker.start();
  }

  @override
  void didUpdateWidget(AskOrb old) {
    super.didUpdateWidget(old);
    if (old.mood != widget.mood || old.stamp != widget.stamp) _since = DateTime.now();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _tick(Duration now) {
    final dt = _last == null ? 0.0 : math.min(0.1, (now - _last!).inMicroseconds / 1e6);
    _last = now;
    final held = DateTime.now().difference(_since).inMilliseconds / 1000;
    final l = widget.level.clamp(0.0, 1.0);
    // Where each mood wants the look to be.
    final (speed, glow, swell, size, sweep, warm) = switch (widget.mood) {
      OrbMood.idle => (0.6, 1.0, 1.0, 1.0, 0.0, 0.0),
      OrbMood.listening => (0.7, 1.18 + 0.35 * l, 1.4 + 2.2 * l, 1.02 + 0.05 * l, 0.0, 0.0),
      OrbMood.thinking => (1.5, 1.15, 1.2, 0.98, 1.0, 0.0),
      // One soft brightening that fades, the rings drawn in close.
      OrbMood.done => (0.6, 1.0 + 0.55 * math.exp(-2.2 * held), 0.55, 1.0, 0.0, 0.0),
      OrbMood.unsure => (0.6, 0.9, 0.8, 0.99, 0.0, math.exp(-1.5 * held)),
    };
    // Ease towards it: quick enough to follow a voice, never a jump.
    final ease = 1 - math.exp(-dt * 7);
    double toward(double from, double to) => from + (to - from) * ease;
    setState(() {
      _look = OrbLook(
        t: _look.t + dt * speed,
        glow: toward(_look.glow, glow),
        swell: toward(_look.swell, swell),
        size: toward(_look.size, size),
        sweep: toward(_look.sweep, sweep),
        warm: toward(_look.warm, warm),
      );
    });
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: widget.size,
    child: RepaintBoundary(child: CustomPaint(painter: _AskOrbPainter(widget.still ? OrbLook.still : _look))),
  );
}

class _AskOrbPainter extends CustomPainter {
  _AskOrbPainter(this.look);
  final OrbLook look;

  static const _rings = 30, _steps = 44;

  Color _ramp(double u) {
    const set = Rc.ramp;
    final p = u.clamp(0.0, 0.9999) * (set.length - 1);
    final i = p.floor();
    return Color.lerp(set[i], set[i + 1], p - i)!;
  }

  List<Offset> _ring(int i, Offset c, double r) {
    final t = look.t;
    final tilt = i / _rings * math.pi + t * 0.2;
    final lean = 0.5 * math.sin(i * 1.7 + t * 0.26);
    return [
      for (var k = 0; k <= _steps; k++)
        () {
          final a = k / _steps * math.pi * 2;
          final rr = r * (1 + 0.035 * look.swell * math.sin(a * 3 + i + t * 0.8));
          final x = math.cos(a) * rr, y = math.sin(a) * rr * math.cos(tilt);
          return Offset(c.dx + x * math.cos(lean) - y * math.sin(lean), c.dy + x * math.sin(lean) + y * math.cos(lean));
        }(),
    ];
  }

  /// A smooth line through the points: each point only bends the line, as on the website.
  Path _smooth(List<Offset> p) {
    final path = Path()..moveTo(p[0].dx, p[0].dy);
    for (var i = 1; i < p.length - 1; i++) {
      final q = p[i + 1];
      path.quadraticBezierTo(p[i].dx, p[i].dy, (p[i].dx + q.dx) / 2, (p[i].dy + q.dy) / 2);
    }
    path.lineTo(p.last.dx, p.last.dy);
    return path;
  }

  /// A soft light, as the computer's blurred disc: brightest in the middle, gone at the edge.
  void _haze(Canvas canvas, Offset c, Color color, double alpha, double radius) {
    final reach = radius * 1.4;
    canvas.drawCircle(
      c,
      reach,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: alpha * 0.6), color.withValues(alpha: alpha * 0.35), color.withValues(alpha: 0)],
          stops: const [0, 0.4, 1],
        ).createShader(Rect.fromCircle(center: c, radius: reach)),
    );
  }

  /// The lit edge, as if the light inside catches the rim: a thin violet line all round, a
  /// brighter one where the light falls (top left) fading out to each side, its colour drifting
  /// slowly between aqua and sky, and a faint pink back-light opposite.
  void _rim(Canvas canvas, Offset c, double r, double glow) {
    const light = -0.75 * math.pi;
    final rect = Rect.fromCircle(center: c, radius: r);
    final thin = (r * 0.08).clamp(0.6, 1.2), halo = (r * 0.28).clamp(1.6, 4.0);
    Paint pen(double w, Color col, double a) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..color = col.withValues(alpha: a.clamp(0.0, 1.0));
    final violet = Rc.ramp.last;
    canvas.drawCircle(c, r, pen(halo, violet, 0.12 * glow));
    canvas.drawCircle(c, r, pen(thin, violet, 0.5 * glow));
    final lit = Color.lerp(_ramp(0.15 + 0.35 * (0.5 - 0.5 * math.cos(look.t * 0.04))), Colors.white, 0.35)!;
    for (final (span, a) in const [(1.3, 0.22), (0.85, 0.28), (0.45, 0.34)]) {
      canvas.drawArc(rect, light - span, span * 2, false, pen(halo, lit, a * 0.4 * glow));
      canvas.drawArc(rect, light - span, span * 2, false, pen(thin, lit, a * glow));
    }
    canvas.drawArc(rect, light + math.pi - 0.6, 1.2, false, pen(thin, Rc.pink, 0.3 * glow));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide * 0.4 * look.size;
    final glow = math.min(look.glow, 1.6);
    // Neon round the ball: violet all round, aqua where the light falls, pink low on the
    // other side; then the light inside, a soft white-aqua heart the rings wind round.
    final aqua = Rc.ramp[1];
    _haze(canvas, c, Rc.ramp.last, 0.55 * glow, r * 2.0);
    _haze(canvas, c + Offset(-r * 0.4, -r * 0.4), aqua, 0.3 * glow, r * 1.15);
    _haze(canvas, c + Offset(r * 0.35, r * 0.45), Rc.pink, 0.2 * glow, r * 1.0);
    _haze(canvas, c + Offset(-r * 0.08, -r * 0.1), Color.lerp(aqua, Colors.white, 0.55)!, 0.62 * glow, r * 0.8);
    final t = look.t;
    for (var i = 0; i < _rings; i++) {
      final path = _smooth(_ring(i, c, r));
      final accent = i % 5 == 0;
      var color = accent ? Rc.pink : _ramp((i / _rings + t * 0.02) % 1);
      if (look.warm > 0.01) color = Color.lerp(color, Rc.amber, 0.6 * look.warm)!;
      final pulse = math.pow(0.5 + 0.5 * math.sin(t * 0.7 + i * 0.9), 3);
      // Thinking: a light running round, brightest on the rings it passes.
      final sweep = look.sweep * math.pow(0.5 + 0.5 * math.sin(t * 2.4 - i * 0.42), 6);
      final alpha = math.min(1.0, (0.2 + 0.36 * pulse) * look.glow + 0.45 * sweep).toDouble();
      final core = Color.lerp(color, Colors.white, 0.12 + 0.4 * sweep)!;
      Paint pen(double width, Color c, double a) => Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = c.withValues(alpha: a.clamp(0.0, 1.0));
      if (accent) {
        // The accent rings carry a faint halo.
        canvas.drawPath(path, pen(4.4, color, alpha * 0.077));
        canvas.drawPath(path, pen(3.6, color, alpha * 0.196));
      }
      canvas.drawPath(path, pen(0.8, core, alpha));
    }
    _rim(canvas, c, r * 1.05, glow);
  }

  @override
  bool shouldRepaint(_AskOrbPainter old) => old.look != look;
}
