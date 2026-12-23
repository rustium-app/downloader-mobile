import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme.dart';

/// What Just ask's face is doing.
enum OrbMood { idle, listening, thinking, done, unsure }

/// Glim: Just ask's face. The Stream orb grown up, thirty thin rings of neon light (every fifth
/// one pink) with two block eyes (rustium-brand/rustio/rustio-3-glim.png):
/// - idle: the rings turn slowly, each at its own pace, and it blinks;
/// - listening: the rings gather into one level band that moves with the voice;
/// - thinking: they fall into an even pattern and turn together;
/// - done: they come to rest as a calm globe, a green light passes through once, the eyes smile.
/// Moods ease into each other; nothing bounces.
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

/// One frame: the clock, how much of each arrangement shows (they add up to 1), and the rest.
class _Look {
  _Look({this.t = 4.2, this.idle = 1, this.band = 0, this.even = 0, this.globe = 0, this.level = 0, this.warm = 0, this.glow = 1, this.blink = 0, this.green = -1});
  double t, idle, band, even, globe, level, warm, glow, blink;

  /// Where the green light is passing, -1 (top) to 1 (bottom); below -1 when it is not.
  double green;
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
    final (speed, glow) = switch (m) {
      OrbMood.idle => (0.6, 1.0),
      OrbMood.listening => (0.7, 1.15 + 0.3 * widget.level.clamp(0.0, 1.0)),
      OrbMood.thinking => (1.4, 1.12),
      OrbMood.done => (0.35, 1.0 + 0.4 * math.exp(-2 * held)),
      OrbMood.unsure => (0.6, 0.9),
    };
    final ease = 1 - math.exp(-dt * 6);
    double toward(double from, double to) => from + (to - from) * ease;
    final l = _look;
    l.t += dt * speed;
    l.idle = toward(l.idle, m == OrbMood.idle || m == OrbMood.unsure ? 1 : 0);
    l.band = toward(l.band, m == OrbMood.listening ? 1 : 0);
    l.even = toward(l.even, m == OrbMood.thinking ? 1 : 0);
    l.globe = toward(l.globe, m == OrbMood.done ? 1 : 0);
    final sum = l.idle + l.band + l.even + l.globe;
    l
      ..idle /= sum
      ..band /= sum
      ..even /= sum
      ..globe /= sum
      ..level = toward(l.level, m == OrbMood.listening ? widget.level.clamp(0.0, 1.0) : 0)
      ..warm = toward(l.warm, m == OrbMood.unsure ? math.exp(-1.5 * held) : 0)
      ..glow = toward(l.glow, glow)
      // A green light passes through the globe once, from top to bottom.
      ..green = m == OrbMood.done && held < 1.4 ? held / 0.7 - 1 : -2;
    // A short blink every few seconds while idle.
    final cycle = _clock % 4.6;
    l.blink = l.idle > 0.6 && cycle > 4.45 ? math.sin((cycle - 4.45) / 0.15 * math.pi) : 0;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: widget.size,
    child: RepaintBoundary(child: CustomPaint(painter: _GlimPainter(widget.still ? _Look() : _look, small: widget.size < 44))),
  );
}

class _GlimPainter extends CustomPainter {
  _GlimPainter(this.look, {required this.small})
    : _key = Object.hash(look.t, look.idle, look.band, look.even, look.globe, look.level, look.warm, look.glow, look.blink, look.green);
  final _Look look;

  /// A small orb (the top bar): rim and eyes, the lines only faint.
  final bool small;
  final int _key;

  static const _rings = 30, _steps = 40;

  Color _ramp(double u) {
    const set = Rc.ramp;
    final p = u.clamp(0.0, 0.9999) * (set.length - 1);
    final i = p.floor();
    return Color.lerp(set[i], set[i + 1], p - i)!;
  }

  /// Ring [i] as a centre offset, its two radii and its turn, mixed from the four arrangements.
  (double, double, double, double) _shape(int i, double r) {
    final t = look.t;
    final own = 0.75 + 0.5 * ((i * 0.618) % 1);
    // Idle: each ring at its own tilt and pace.
    final tilt = i / _rings * math.pi + t * 0.2 * own;
    final idle = (0.0, r, r * math.cos(tilt), 0.5 * math.sin(i * 1.7 + t * 0.26 * own));
    // Listening: one level band, as tall as the voice is loud.
    final band = (0.0, r, r * (0.05 + 0.28 * look.level + 0.03 * math.sin(i * 0.9 + t * 3)), 0.03 * math.sin(i + t));
    // Thinking: an even pattern turning together.
    final even = (0.0, r, r * 0.4, i / _rings * math.pi + t * 0.9);
    // Done: a calm globe of level lines.
    final lat = -1.3 + 2.6 * i / (_rings - 1);
    final globe = (r * math.sin(lat), r * math.cos(lat), r * math.cos(lat) * 0.13, 0.0);
    double mix(double Function((double, double, double, double)) of) =>
        of(idle) * look.idle + of(band) * look.band + of(even) * look.even + of(globe) * look.globe;
    return (mix((s) => s.$1), mix((s) => s.$2), mix((s) => s.$3), mix((s) => s.$4));
  }

  Path _ring(int i, Offset c, double r) {
    final (cy, rx, ry, turn) = _shape(i, r);
    final path = Path();
    for (var k = 0; k <= _steps; k++) {
      final a = k / _steps * math.pi * 2;
      final wobble = 1 + 0.03 * look.idle * math.sin(a * 3 + i + look.t * 0.8);
      final x = math.cos(a) * rx * wobble, y = math.sin(a) * ry;
      final p = Offset(c.dx + x * math.cos(turn) - y * math.sin(turn), c.dy + cy + x * math.sin(turn) + y * math.cos(turn));
      k == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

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

  Paint _pen(double w, Color c, double a) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..color = c.withValues(alpha: a.clamp(0.0, 1.0));

  void _eyes(Canvas canvas, Offset c, double r) {
    final white = Paint()..color = const Color(0xFFF5F5F7);
    final glow = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.05);
    // Open eyes: tall while listening, small while thinking; the blink squeezes them shut.
    final open = 1 - look.globe;
    if (open > 0.02) {
      final w = r * (0.15 * look.idle + 0.12 * look.band + 0.14 * look.even + 0.14 * look.globe);
      final h = r * (0.34 * look.idle + 0.40 * look.band + 0.22 * look.even + 0.3 * look.globe) * (1 - 0.85 * look.blink);
      for (final side in const [-1.0, 1.0]) {
        final rect = RRect.fromRectAndRadius(Rect.fromCenter(center: c + Offset(side * r * 0.2, 0), width: w, height: h), Radius.circular(w * 0.45));
        canvas.drawRRect(rect.inflate(r * 0.02), glow..color = Colors.white.withValues(alpha: 0.35 * open));
        canvas.drawRRect(rect, white..color = const Color(0xFFF5F5F7).withValues(alpha: open));
      }
    }
    // Done: smiling block eyes, each a small caret of three squares.
    if (look.globe > 0.02) {
      final s = r * 0.075;
      for (final side in const [-1.0, 1.0]) {
        final e = c + Offset(side * r * 0.2, 0);
        for (final (dx, dy) in const [(-1.0, 0.5), (0.0, -0.5), (1.0, 0.5)]) {
          canvas.drawRect(Rect.fromCenter(center: e + Offset(dx * s, dy * s), width: s, height: s), white..color = const Color(0xFFF5F5F7).withValues(alpha: look.globe));
        }
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide * 0.4;
    final glow = math.min(look.glow, 1.6);
    final aqua = Rc.ramp[1];
    _haze(canvas, c, Rc.ramp.last, 0.5 * glow, r * 2.0);
    _haze(canvas, c + Offset(-r * 0.4, -r * 0.4), aqua, 0.25 * glow, r * 1.15);
    _haze(canvas, c + Offset(r * 0.35, r * 0.45), Rc.pink, 0.18 * glow, r * 1.0);
    // Dark inside, so the eyes read on the light theme too.
    canvas.drawCircle(c, r * 1.02, Paint()..color = const Color(0xF2050507));
    final t = look.t;
    for (var i = 0; i < _rings; i++) {
      final accent = i % 5 == 0;
      var color = accent ? Rc.pink : _ramp((i / _rings + t * 0.02) % 1);
      if (look.warm > 0.01) color = Color.lerp(color, Rc.amber, 0.6 * look.warm)!;
      if (look.green >= -1.2) {
        final y = math.sin(-1.3 + 2.6 * i / (_rings - 1));
        final pass = math.exp(-math.pow((y - look.green) / 0.28, 2)) * look.globe;
        color = Color.lerp(color, Rc.n1, pass.clamp(0.0, 1.0))!;
      }
      final pulse = math.pow(0.5 + 0.5 * math.sin(t * 0.7 + i * 0.9), 3) * look.idle;
      final alpha = math.min(1.0, (0.28 + 0.3 * pulse + 0.2 * (1 - look.idle)) * look.glow) * (small ? 0.45 : 1);
      final path = _ring(i, c, r);
      if (accent && !small) canvas.drawPath(path, _pen(3.2, color, alpha * 0.18));
      canvas.drawPath(path, _pen(small ? 0.6 : 0.9, color, alpha));
    }
    // The rim: a violet line all round, lit from the top left.
    final rect = Rect.fromCircle(center: c, radius: r * 1.05);
    final rim = small ? 1.6 : 1.1;
    canvas.drawCircle(c, r * 1.05, _pen(rim * 3, Rc.ramp.last, 0.14 * glow));
    canvas.drawCircle(c, r * 1.05, _pen(rim, Rc.ramp.last, 0.7 * glow));
    canvas.drawArc(rect, -0.75 * math.pi - 0.9, 1.8, false, _pen(rim, Color.lerp(aqua, Colors.white, 0.3)!, 0.6 * glow));
    canvas.drawArc(rect, 0.25 * math.pi - 0.6, 1.2, false, _pen(rim, Rc.pink, 0.45 * glow));
    _eyes(canvas, c, r);
  }

  @override
  bool shouldRepaint(_GlimPainter old) => old._key != _key || old.small != small;
}
