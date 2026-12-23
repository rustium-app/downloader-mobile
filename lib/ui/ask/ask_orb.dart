import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme.dart';

/// What Just ask's face is doing.
enum OrbMood { idle, listening, thinking, done, unsure }

/// Glim: Just ask's face, the orb's thirty lines of light with two block eyes. The numbers are
/// the computer's (rustium crates/app/src/ask/glim.rs and face.rs, from the brand drawings in
/// rustium-brand/rustio), so both look the same:
/// - idle: the lines turn slowly, each at its own pace, and it blinks;
/// - listening: the lines gather into one level band that moves with the voice, eyes taller;
/// - thinking: an even pattern turning together, eyes narrowed and glancing aside;
/// - done: a calm level globe, green passes through once, the eyes close, pleased.
/// Each mood is a set of numbers and the face eases from one to the next: no bounce or flash.
class AskOrb extends StatefulWidget {
  const AskOrb({super.key, this.size = 64, this.mood = OrbMood.idle, this.level = 0, this.stamp = 0, this.still = false});
  final double size;
  final OrbMood mood;

  /// The voice's loudness, 0 to 1, while listening.
  final double level;

  /// Counts answers, so a second "done" plays again.
  final int stamp;

  /// One still frame (the top bar).
  final bool still;

  @override
  State<AskOrb> createState() => _AskOrbState();
}

const _lines = 30;

/// One line: an ellipse with half axes [rx] and [ry] (shares of the radius), turned by [turn]
/// and moved down by [lift] (a share of the radius).
class _Line {
  const _Line(this.rx, this.ry, this.turn, this.lift);
  final double rx, ry, turn, lift;
}

/// Where line [i] wants to be in [mood] at [t] seconds of motion, with the voice at [level].
_Line _target(OrbMood mood, int i, double t, double level) {
  const n = _lines;
  final tilt = i / n * math.pi;
  switch (mood) {
    case OrbMood.listening:
      final band = 0.035 + 0.3 * math.pow(math.cos(tilt).abs(), 1.6);
      return _Line(
        0.94 + 0.06 * math.sin(i * 2.3),
        band * (0.55 + 0.9 * level.clamp(0.0, 1.0)),
        (7 * math.sin(i * 1.7) + 2 * math.sin(t * 0.9 + i)) * math.pi / 180,
        0,
      );
    case OrbMood.thinking:
      return _Line(1, 0.44, i * math.pi / n + t * 0.35, 0);
    case OrbMood.done:
      final y = (i - (n - 1) / 2) / (n / 2) * 0.93;
      final rx = math.sqrt(math.max(0.01, 1 - y * y));
      return _Line(rx, rx * 0.15, 0, y);
    case OrbMood.idle:
    case OrbMood.unsure:
      final pace = 0.75 + 0.5 * ((i * 0.618034) % 1);
      return _Line(1, math.cos(tilt + t * 0.2 * pace), 0.5 * math.sin(i * 1.7 + t * 0.26), 0);
  }
}

/// From one turn towards another the short way round: a line looks the same after half a turn.
double _turnToward(double from, double to, double ease) {
  final d = ((to - from + math.pi / 2) % math.pi) - math.pi / 2;
  return from + d * ease;
}

/// The eyes: their height (1 at rest), where they glance, how far they have closed into the
/// pleased chevrons, and a blink.
class _Eyes {
  const _Eyes({this.height = 1, this.lookX = 0, this.lookY = 0, this.happy = 0, this.blink = 0});
  final double height, lookX, lookY, happy, blink;
}

/// A blink closes and opens the eyes in a sixth of a second, every 4.7 seconds.
double _blink(double clock) {
  final c = (clock + 1.3) % 4.7;
  return c < 0.16 ? 1 - (c / 0.08 - 1).abs() : 0;
}

_Eyes _eyesFor(OrbMood mood, double clock) => switch (mood) {
  OrbMood.idle => _Eyes(blink: _blink(clock)),
  OrbMood.listening => const _Eyes(height: 1.32),
  OrbMood.thinking => const _Eyes(height: 0.86, lookX: 0.076),
  OrbMood.done => const _Eyes(happy: 1),
  OrbMood.unsure => const _Eyes(height: 0.8, lookY: 0.03),
};

/// One frame of the face.
class _Look {
  _Look() : lines = [for (var i = 0; i < _lines; i++) _target(OrbMood.idle, i, 4.2, 0)];
  final List<_Line> lines;
  double t = 4.2, glow = 1, warm = 0, sweep = 0;

  /// Seconds since a done answer (green passes through), large when there is none.
  double done = 9;
  _Eyes eyes = const _Eyes();
}

class _AskOrbState extends State<AskOrb> with SingleTickerProviderStateMixin {
  /// Only an orb that moves has a clock; the top bar's still one never makes one.
  Ticker? _ticker;
  final _Look _look = _Look();
  Duration? _last;
  DateTime _since = DateTime.now();
  double _clock = 0;

  @override
  void initState() {
    super.initState();
    if (!widget.still) _ticker = createTicker(_tick)..start();
  }

  @override
  void didUpdateWidget(AskOrb old) {
    super.didUpdateWidget(old);
    if (old.mood != widget.mood || old.stamp != widget.stamp) _since = DateTime.now();
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }

  void _tick(Duration now) {
    final dt = _last == null ? 0.0 : math.min(0.1, (now - _last!).inMicroseconds / 1e6);
    _last = now;
    _clock += dt;
    final held = DateTime.now().difference(_since).inMilliseconds / 1000;
    final m = widget.mood;
    final level = widget.level.clamp(0.0, 1.0);
    final (speed, glow, sweep, warm) = switch (m) {
      OrbMood.idle => (0.6, 1.0, 0.0, 0.0),
      OrbMood.listening => (0.7, 1.18 + 0.35 * level, 0.0, 0.0),
      OrbMood.thinking => (1.5, 1.15, 1.0, 0.0),
      OrbMood.done => (0.6, 1.0 + 0.55 * math.exp(-2.2 * held), 0.0, 0.0),
      OrbMood.unsure => (0.6, 0.9, 0.0, math.exp(-1.5 * held)),
    };
    // Shapes ease slower than light and eyes.
    final shape = 1 - math.exp(-5 * dt), light = 1 - math.exp(-7 * dt);
    double toward(double a, double b, double e) => a + (b - a) * e;
    final l = _look;
    l.t += dt * speed;
    for (var i = 0; i < _lines; i++) {
      final from = l.lines[i], to = _target(m, i, l.t, level);
      l.lines[i] = _Line(
        toward(from.rx, to.rx, shape),
        toward(from.ry, to.ry, shape),
        _turnToward(from.turn, to.turn, shape),
        toward(from.lift, to.lift, shape),
      );
    }
    l
      ..glow = toward(l.glow, glow, light)
      ..sweep = toward(l.sweep, sweep, light)
      ..warm = toward(l.warm, warm, light)
      ..done = m == OrbMood.done ? held : 9;
    final e = l.eyes, want = _eyesFor(m, _clock);
    l.eyes = _Eyes(
      height: toward(e.height, want.height, light),
      lookX: toward(e.lookX, want.lookX, light),
      lookY: toward(e.lookY, want.lookY, light),
      happy: toward(e.happy, want.happy, light),
      blink: want.blink,
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: widget.size,
    child: RepaintBoundary(child: CustomPaint(painter: _GlimPainter(_look, _clock))),
  );
}

class _GlimPainter extends CustomPainter {
  _GlimPainter(this.look, this.clock);
  final _Look look;
  final double clock;

  static const _steps = 44;
  static const _eyeApart = 0.22, _eyeDown = 0.045, _eyeWide = 0.159, _eyeTall = 0.303;
  static const _eye = Color(0xFFF5F5F7);

  Color _ramp(double u) {
    const set = Rc.ramp;
    final p = u.clamp(0.0, 0.9999) * (set.length - 1);
    final i = p.floor();
    return Color.lerp(set[i], set[i + 1], p - i)!;
  }

  Path _path(_Line l, Offset c, double r) {
    final cs = math.cos(l.turn), sn = math.sin(l.turn);
    final path = Path();
    for (var k = 0; k <= _steps; k++) {
      final a = k / _steps * math.pi * 2;
      final x = math.cos(a) * l.rx, y = math.sin(a) * l.ry;
      final p = Offset(c.dx + (x * cs - y * sn) * r, c.dy + (x * sn + y * cs + l.lift) * r);
      k == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  /// How green line [i] is while a done answer is [held] seconds old: one band passing down.
  double _green(int i, double held) {
    final y = (i - (_lines - 1) / 2) / (_lines / 2);
    final pass = -1.4 + 2.8 * held;
    return (i % 3 == 0 ? 0.85 : 0.35) * math.exp(-math.pow((y - pass) / 0.3, 2));
  }

  Paint _pen(double w, Color c, double a) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..color = c.withValues(alpha: a.clamp(0.0, 1.0));

  void _haze(Canvas canvas, Offset c, Color color, double alpha, double radius) {
    final reach = radius * 1.4;
    canvas.drawCircle(
      c,
      reach,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha * 0.6),
            color.withValues(alpha: alpha * 0.35),
            color.withValues(alpha: 0),
          ],
          stops: const [0, 0.4, 1],
        ).createShader(Rect.fromCircle(center: c, radius: reach)),
    );
  }

  void _rim(Canvas canvas, Offset c, double r, double glow) {
    const light = -0.75 * math.pi;
    final rect = Rect.fromCircle(center: c, radius: r);
    final thin = (r * 0.08).clamp(0.6, 1.2), halo = (r * 0.28).clamp(1.6, 4.0);
    final violet = Rc.ramp.last;
    canvas.drawCircle(c, r, _pen(halo, violet, 0.12 * glow));
    canvas.drawCircle(c, r, _pen(thin, violet, 0.5 * glow));
    final lit = Color.lerp(_ramp(0.15 + 0.35 * (0.5 - 0.5 * math.cos(look.t * 0.04))), Colors.white, 0.35)!;
    for (final (span, a) in const [(1.3, 0.22), (0.85, 0.28), (0.45, 0.34)]) {
      canvas.drawArc(rect, light - span, span * 2, false, _pen(halo, lit, a * 0.4 * glow));
      canvas.drawArc(rect, light - span, span * 2, false, _pen(thin, lit, a * glow));
    }
    canvas.drawArc(rect, light + math.pi - 0.6, 1.2, false, _pen(thin, Rc.pink, 0.3 * glow));
  }

  void _eyes(Canvas canvas, Offset c, double r) {
    final e = look.eyes;
    final open = 1 - e.happy;
    if (open > 0.01) {
      final h = _eyeTall * e.height * (1 - 0.9 * e.blink);
      final corner = math.min(_eyeWide * 0.3, h / 2);
      for (final x in const [-_eyeApart, _eyeApart]) {
        final rect = Rect.fromLTWH(c.dx + (x - _eyeWide / 2 + e.lookX) * r, c.dy + (_eyeDown - h / 2 + e.lookY) * r, _eyeWide * r, h * r);
        canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(corner * r)), Paint()..color = _eye.withValues(alpha: open));
      }
    }
    if (e.happy > 0.01) {
      // Pleased: each eye a little chevron of three cells.
      const s = _eyeWide * 0.56;
      for (final x in const [-_eyeApart, _eyeApart]) {
        for (final (dx, dy) in const [(-1.5, 0.35), (-0.5, -0.65), (0.5, 0.35)]) {
          final rect = Rect.fromLTWH(c.dx + (x + dx * s) * r, c.dy + (_eyeDown + dy * s) * r, s * r, s * r);
          canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(s * r * 0.18)), Paint()..color = _eye.withValues(alpha: e.happy));
        }
      }
    }
  }

  /// Below 32 px: the brand icon (24 grid): a gradient ring, two crossed lines turning slowly,
  /// a black middle and the two eyes.
  void _icon(Canvas canvas, Offset c, double side) {
    final s = side / 24;
    final r = 9.25 * s;
    final aqua = Rc.ramp[1], violet = Rc.ramp.last;
    final turn = 0.56 + look.t * 0.05;
    for (final (k, col) in [(1.0, aqua), (-1.0, violet)]) {
      canvas.drawPath(_path(_Line(1, 3.6 / 9.25, k * turn, 0), c, r), _pen(s, col, 0.8));
    }
    const pieces = 16;
    for (var k = 0; k < pieces; k++) {
      final a0 = k / pieces * math.pi * 2, a1 = (k + 1) / pieces * math.pi * 2;
      final mid = (a0 + a1) / 2;
      final u = 0.5 + 0.23 * (math.cos(mid) + math.sin(mid));
      final col = u < 0.55 ? Color.lerp(aqua, violet, u / 0.55)! : Color.lerp(violet, Rc.pink, (u - 0.55) / 0.45)!;
      canvas.drawArc(Rect.fromCircle(center: c, radius: r), a0, a1 - a0 + 0.02, false, _pen(1.5 * s, col, 0.95)..strokeCap = StrokeCap.butt);
    }
    final middle = c + Offset(0, 0.4 * s);
    canvas.drawCircle(middle, 5.6 * s, Paint()..color = Colors.black);
    final e = look.eyes;
    final h = 4.8 * s * e.height * (1 - 0.9 * e.blink);
    for (final x in const [-2.3, 2.3]) {
      final rect = Rect.fromLTWH(c.dx + (x - 1.1) * s, middle.dy - h / 2, 2.2 * s, h);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(0.7 * s)), Paint()..color = _eye);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    if (size.shortestSide < 32) return _icon(canvas, c, size.shortestSide);
    final r = size.shortestSide * 0.4;
    final glow = math.min(look.glow, 1.6);
    final aqua = Rc.ramp[1];
    // Soft light behind the sphere: violet all round, aqua where the light falls, pink low on the other side.
    _haze(canvas, c, Rc.ramp.last, 0.55 * glow, r * 2.0);
    _haze(canvas, c + Offset(-r * 0.4, -r * 0.4), aqua, 0.3 * glow, r * 1.15);
    _haze(canvas, c + Offset(r * 0.35, r * 0.45), Rc.pink, 0.2 * glow, r * 1.0);
    final t = look.t;
    for (var i = 0; i < _lines; i++) {
      final accent = i % 5 == 0;
      var color = accent ? Rc.pink : _ramp((i / _lines + t * 0.02) % 1);
      if (look.done < 3) color = Color.lerp(color, Rc.n1, _green(i, look.done).clamp(0.0, 1.0))!;
      if (look.warm > 0.01) color = Color.lerp(color, Rc.amber, 0.6 * look.warm)!;
      final pulse = math.pow(0.5 + 0.5 * math.sin(t * 0.7 + i * 0.9), 3);
      // Thinking: a light running round, brightest on the lines it passes.
      final sweep = look.sweep * math.pow(0.5 + 0.5 * math.sin(t * 2.4 - i * 0.42), 6);
      final alpha = math.min(1.0, (0.2 + 0.36 * pulse) * look.glow + 0.45 * sweep).toDouble();
      final core = Color.lerp(color, Colors.white, 0.12 + 0.4 * sweep)!;
      final path = _path(look.lines[i], c, r);
      if (accent) {
        canvas.drawPath(path, _pen(4.4, color, alpha * 0.077));
        canvas.drawPath(path, _pen(3.6, color, alpha * 0.2));
      }
      canvas.drawPath(path, _pen(0.8, core, alpha));
    }
    _rim(canvas, c, r * 1.05, glow);
    // A dark veil behind the eyes, soft at its edge, so they read over any line.
    final veil = c + Offset(0, r * 0.03);
    canvas.drawCircle(
      veil,
      r * 0.72,
      Paint()
        ..shader = RadialGradient(
          colors: [Colors.black.withValues(alpha: 0.82), Colors.black.withValues(alpha: 0.82), Colors.black.withValues(alpha: 0)],
          stops: const [0, 0.42 / 0.72, 1],
        ).createShader(Rect.fromCircle(center: veil, radius: r * 0.72)),
    );
    _eyes(canvas, c, r);
  }

  @override
  bool shouldRepaint(_GlimPainter old) => true;
}
