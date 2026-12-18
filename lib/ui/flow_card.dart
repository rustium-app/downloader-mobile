import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../format.dart' as f;
import '../model/store.dart';
import 'theme.dart';
import 'widgets.dart';

/// The top card: the overall speed in our own figures over a live chart drawn as a bundle of
/// thin glowing filaments (the flowing light of the website), plus small facts underneath.
class FlowCard extends StatefulWidget {
  const FlowCard({super.key, required this.store});
  final Store store;

  @override
  State<FlowCard> createState() => _FlowCardState();
}

class _FlowCardState extends State<FlowCard> with SingleTickerProviderStateMixin {
  // A slow drift so the filaments breathe a little even at a steady speed.
  late final AnimationController _drift = AnimationController(vsync: this, duration: const Duration(seconds: 9))..repeat();

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final (num, unit) = f.speedParts(s.downSpeed);
    final active = s.activeCount;
    final queued = s.queuedCount;
    final eta = s.etaAll;
    final line = active == 0
        ? (s.jobs.isEmpty ? 'Ready when you are' : (queued > 0 ? '$queued waiting' : 'Nothing downloading'))
        : ['$active downloading', if (queued > 0) '$queued waiting', if (eta != null) '${f.eta(eta)} left'].join(' · ');
    final nets = s.networks.where((n) => n.enabled && n.id != 'system').toList();
    return Panel(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _drift,
              builder: (_, __) => CustomPaint(painter: _Filaments(s.history.toList(), _drift.value, active > 0)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Glyph('speed', size: 16),
                const SizedBox(width: 7),
                const Text('Speed', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                const Spacer(),
                _Ring(value: s.overallShare, live: active > 0),
              ]),
              const SizedBox(height: 10),
              Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                active > 0
                    ? NeonText(num, style: fig(38, weight: FontWeight.w700))
                    : Text(num, style: fig(38, weight: FontWeight.w700, color: Rc.soft)),
                const SizedBox(width: 5),
                Text(unit, style: fig(14, color: Rc.soft)),
              ]),
              const SizedBox(height: 3),
              Text(line, style: const TextStyle(fontSize: 12, color: Rc.soft)),
              const SizedBox(height: 46),
              Row(children: [
                _Fact(icon: 'connections', value: '${s.jobs.fold<int>(0, (a, j) => a + (j.running ? j.connections : 0))}', label: 'Connections'),
                _Fact(icon: 'hourglass', value: f.size(s.leftBytes), label: 'Left to get'),
                _Fact(
                  icon: nets.any((n) => n.kind == 'phone') ? 'phone' : 'wifi',
                  value: nets.isEmpty ? '1' : '${nets.length}',
                  label: nets.length > 1 ? 'Networks' : 'Network',
                ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.value, required this.label});
  final String icon, value, label;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Row(children: [
          Glyph(icon, size: 14),
          const SizedBox(width: 6),
          Flexible(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(value, style: fig(12.5), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(label, style: const TextStyle(fontSize: 10.5, color: Rc.muted), maxLines: 1),
            ]),
          ),
        ]),
      );
}

/// Overall progress as a thin lit ring with the share in the middle.
class _Ring extends StatelessWidget {
  const _Ring({required this.value, required this.live});
  final double value;
  final bool live;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(end: value),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
        builder: (_, v, __) => SizedBox(
          width: 40,
          height: 40,
          child: CustomPaint(
            painter: _RingPainter(v, live),
            child: Center(child: Text(f.percent(v), style: fig(10, color: live ? Rc.text : Rc.soft))),
          ),
        ),
      );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.v, this.live);
  final double v;
  final bool live;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(2, 2, size.width - 4, size.height - 4);
    canvas.drawArc(r, 0, math.pi * 2, false, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0x1FFFFFFF));
    if (v <= 0) return;
    final shader = SweepGradient(colors: [...Rc.ramp, Rc.n1], transform: const GradientRotation(-math.pi / 2)).createShader(r);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..shader = shader;
    if (live) {
      canvas.drawArc(r, -math.pi / 2, math.pi * 2 * v, false, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..shader = shader
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
    }
    canvas.drawArc(r, -math.pi / 2, math.pi * 2 * v, false, p);
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.v != v || o.live != live;
}

/// The speed history as a bundle of thin strands. Each strand follows the same curve with its
/// own small offset and colour, so together they read as one ribbon of light.
class _Filaments extends CustomPainter {
  _Filaments(this.history, this.drift, this.live);
  final List<double> history;
  final double drift;
  final bool live;

  @override
  void paint(Canvas canvas, Size size) {
    if (history.isEmpty) return;
    final top = size.height * 0.52;
    final bottom = size.height - 44;
    final band = bottom - top;
    final peak = history.fold<double>(1, math.max) * 1.15;
    const strands = 9;
    final n = history.length;
    final shader = Rc.rampGradient().createShader(Offset.zero & size);
    canvas.saveLayer(Offset.zero & size, Paint());
    for (var k = 0; k < strands; k++) {
      final spread = (k - strands / 2) / strands;
      final path = Path();
      for (var i = 0; i < n; i++) {
        final x = size.width * i / (n - 1);
        final v = _smooth(i) / peak;
        final wave = math.sin(i / n * math.pi * 3 + drift * math.pi * 2 + k * 0.7) * (2 + band * 0.06);
        final y = bottom - v * band * 0.9 + spread * (6 + v * 10) + wave * (live ? 1 : 0.4);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      final alpha = (1 - (spread.abs() * 1.6)).clamp(0.15, 1.0) * (live ? 0.85 : 0.35);
      if (k == strands ~/ 2 && live) {
        canvas.drawPath(path, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..shader = shader
          ..color = Colors.white.withValues(alpha: 0.4)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      }
      canvas.drawPath(path, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..shader = shader
        ..color = Colors.white.withValues(alpha: alpha));
    }
    // Fade the strands out to the left, where the history is oldest.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = const LinearGradient(colors: [Color(0x00FFFFFF), Color(0xFFFFFFFF)], stops: [0, 0.35]).createShader(Offset.zero & size),
    );
    canvas.restore();
  }

  double _smooth(int i) {
    var sum = 0.0, w = 0.0;
    for (var d = -3; d <= 3; d++) {
      final j = (i + d).clamp(0, history.length - 1);
      final k = 4.0 - d.abs();
      sum += history[j] * k;
      w += k;
    }
    return sum / w;
  }

  @override
  bool shouldRepaint(_Filaments o) => true;
}
