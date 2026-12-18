import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../model/geo.dart';
import 'theme.dart';

/// Peers in one country, for the globe.
class PeerSpot {
  const PeerSpot(this.country, this.peers, this.bytes);
  final Country country;
  final int peers;
  final int bytes;
}

/// A slowly turning globe drawn like the website's Stream sphere: thin neon filaments on black.
/// Each country with peers glows; filaments of light run from home to them.
class PeerGlobe extends StatefulWidget {
  const PeerGlobe({super.key, required this.spots, this.home, this.size = 260});
  final List<PeerSpot> spots;
  final Country? home;
  final double size;

  @override
  State<PeerGlobe> createState() => _PeerGlobeState();
}

class _PeerGlobeState extends State<PeerGlobe> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 60))..repeat();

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
        builder: (_, _) => CustomPaint(painter: _GlobePainter(widget.spots, widget.home, _c.value)),
      ),
    ),
  );
}

class _GlobePainter extends CustomPainter {
  _GlobePainter(this.spots, this.home, this.t);
  final List<PeerSpot> spots;
  final Country? home;
  final double t;

  static const _tilt = 0.38;

  /// Lat/lon in degrees to screen position and depth (z > 0 faces us).
  (Offset, double) _project(double lat, double lon, Offset c, double r, double spin) {
    final phi = lat * math.pi / 180;
    final lam = lon * math.pi / 180 - spin;
    final x = math.cos(phi) * math.sin(lam);
    final y = math.sin(phi);
    final z = math.cos(phi) * math.cos(lam);
    final y2 = y * math.cos(_tilt) - z * math.sin(_tilt);
    final z2 = y * math.sin(_tilt) + z * math.cos(_tilt);
    return (Offset(c.dx + x * r, c.dy - y2 * r), z2);
  }

  Color _ramp(double f) {
    final stops = Rc.ramp;
    final p = (f % 1) * (stops.length - 1);
    final i = p.floor().clamp(0, stops.length - 2);
    return Color.lerp(stops[i], stops[i + 1], p - i)!;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide * 0.42;
    // Start the spin facing home, then turn slowly.
    final homeLon = home?.lon ?? 78;
    final spin = homeLon * math.pi / 180 + t * math.pi * 2;

    // A soft haze behind the sphere.
    canvas.drawCircle(
      c,
      r * 1.25,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Rc.n4.withValues(alpha: Rc.light ? 0.10 : 0.18),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r * 1.25)),
    );

    // Meridians and parallels as filaments: bright in front, faint behind.
    for (var m = 0; m < 12; m++) {
      _line(canvas, [for (var k = -90; k <= 90; k += 6) (k.toDouble(), m * 30.0)], c, r, spin, _ramp(m / 12 + t * 0.2));
    }
    for (final lat in [-60.0, -30.0, 0.0, 30.0, 60.0]) {
      _line(canvas, [for (var k = 0; k <= 360; k += 6) (lat, k.toDouble())], c, r, spin, _ramp(0.5 + lat / 300));
    }
    // The rim of the sphere.
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = SweepGradient(colors: [...Rc.ramp, Rc.ramp.first]).createShader(Rect.fromCircle(center: c, radius: r))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );

    // Filaments from home to each country with peers.
    if (home != null) {
      for (var i = 0; i < spots.length; i++) {
        _arc(canvas, home!, spots[i].country, c, r, spin, _ramp(i / math.max(1, spots.length)));
      }
      final (hp, hz) = _project(home!.lat, home!.lon, c, r, spin);
      if (hz > 0) _dot(canvas, hp, 3.2, Colors.white, 1);
    }

    // Peer countries.
    final most = spots.fold<int>(1, (m, s) => math.max(m, s.peers));
    for (var i = 0; i < spots.length; i++) {
      final s = spots[i];
      final (p, z) = _project(s.country.lat, s.country.lon, c, r, spin);
      final pulse = 0.75 + 0.25 * math.sin(t * math.pi * 40 + i);
      final radius = 2.4 + 4.0 * (s.peers / most);
      _dot(canvas, p, radius * (z > 0 ? 1 : 0.7), _ramp(i / math.max(1, spots.length)), z > 0 ? pulse : 0.22);
    }
  }

  void _line(Canvas canvas, List<(double, double)> pts, Offset c, double r, double spin, Color color) {
    final front = Path(), back = Path();
    bool? lastFront;
    for (final (lat, lon) in pts) {
      final (p, z) = _project(lat, lon, c, r, spin);
      final isFront = z > 0;
      final path = isFront ? front : back;
      if (lastFront != isFront) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
      lastFront = isFront;
    }
    canvas.drawPath(
      back,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6
        ..color = color.withValues(alpha: 0.10),
    );
    canvas.drawPath(
      front,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = color.withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawPath(
      front,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..color = color.withValues(alpha: 0.6),
    );
  }

  /// A great-circle arc lifted off the surface, drawn where it faces us.
  void _arc(Canvas canvas, Country a, Country b, Offset c, double r, double spin, Color color) {
    final pa = _vec(a.lat, a.lon), pb = _vec(b.lat, b.lon);
    final dot = (pa[0] * pb[0] + pa[1] * pb[1] + pa[2] * pb[2]).clamp(-1.0, 1.0);
    final omega = math.acos(dot);
    if (omega < 0.01) return;
    final path = Path();
    var started = false;
    for (var k = 0; k <= 32; k++) {
      final f = k / 32;
      final s1 = math.sin((1 - f) * omega) / math.sin(omega), s2 = math.sin(f * omega) / math.sin(omega);
      final v = [pa[0] * s1 + pb[0] * s2, pa[1] * s1 + pb[1] * s2, pa[2] * s1 + pb[2] * s2];
      final lift = 1 + 0.18 * math.sin(math.pi * f) * omega / math.pi;
      final lat = math.asin(v[1].clamp(-1.0, 1.0)) * 180 / math.pi;
      final lon = math.atan2(v[0], v[2]) * 180 / math.pi;
      final (p, z) = _project(lat, lon, c, r * lift, spin);
      final pc = c + (p - c);
      if (z <= -0.1) {
        started = false;
        continue;
      }
      if (!started) {
        path.moveTo(pc.dx, pc.dy);
        started = true;
      } else {
        path.lineTo(pc.dx, pc.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = color.withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = color.withValues(alpha: 0.85),
    );
  }

  List<double> _vec(double lat, double lon) {
    final phi = lat * math.pi / 180, lam = lon * math.pi / 180;
    return [math.cos(phi) * math.sin(lam), math.sin(phi), math.cos(phi) * math.cos(lam)];
  }

  void _dot(Canvas canvas, Offset p, double radius, Color color, double alpha) {
    canvas.drawCircle(
      p,
      radius * 2.6,
      Paint()
        ..color = color.withValues(alpha: 0.28 * alpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 1.6),
    );
    canvas.drawCircle(p, radius, Paint()..color = color.withValues(alpha: alpha));
    canvas.drawCircle(p, radius * 0.45, Paint()..color = Colors.white.withValues(alpha: alpha));
  }

  @override
  bool shouldRepaint(_GlobePainter o) => o.t != t || o.spots != spots;
}
